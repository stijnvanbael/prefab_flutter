import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'derive.dart';
import 'openapi_document.dart';
import 'render.dart';
import 'scaffold_model.dart';

export 'openapi_document.dart' show ScaffoldException;
export 'render.dart' show ScaffoldFile;
export 'scaffold_model.dart' show ScaffoldResult;

/// The models scaffolded from an OpenAPI document.
class Scaffold {
  const Scaffold(this.files, this.result);

  /// The Dart files to write.
  final List<ScaffoldFile> files;

  /// The entities and the notes about what was derived and what was left out.
  final ScaffoldResult result;
}

/// Derives annotated Dart models from the OpenAPI document [text] (JSON or
/// YAML), as decided in decision-3: one file per entity, written once and
/// owned by the developer afterwards. With [only], just the named entities
/// (class names or path segments) and their parents.
Scaffold scaffoldModels(String text, {Set<String> only = const {}}) {
  final result = deriveModels(OpenApiDocument.parse(text), only: only);
  if (result.entities.isEmpty) {
    throw ScaffoldException(
      'No entities found: a collection needs a path such as /products with '
      'a list or a create operation and a schema.'
      '${result.notes.isEmpty ? '' : '\n${result.notes.map((n) => '  - $n').join('\n')}'}',
    );
  }
  return Scaffold(renderModels(result), result);
}

/// Reads an OpenAPI document from a file or an `http(s)` URL.
Future<String> readOpenApiDocument(String source) async {
  final uri = Uri.tryParse(source);
  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json, application/yaml');
      final response = await request.close();
      if (response.statusCode != 200) {
        await response.drain<void>();
        throw ScaffoldException(
          'Fetching the document failed with status ${response.statusCode}.',
        );
      }
      return await response.transform(utf8.decoder).join();
    } on SocketException catch (e) {
      throw ScaffoldException('Fetching the document failed: ${e.message}');
    } on HandshakeException catch (e) {
      throw ScaffoldException('Fetching the document failed: ${e.message}');
    } finally {
      client.close();
    }
  }
  final file = File(source);
  if (!file.existsSync()) {
    throw ScaffoldException('File not found: $source');
  }
  return file.readAsString();
}

/// The outcome of [writeScaffold].
class ScaffoldWriteResult {
  ScaffoldWriteResult(this.written, this.skipped);

  /// Paths of the files that were written.
  final List<String> written;

  /// Paths of existing files that were left alone.
  final List<String> skipped;
}

/// Writes [files] into [outDir]. A file that exists is never overwritten
/// unless [force] is set: the developer owns it after the first scaffold.
ScaffoldWriteResult writeScaffold(
  List<ScaffoldFile> files,
  String outDir, {
  bool force = false,
}) {
  final written = <String>[];
  final skipped = <String>[];
  for (final f in files) {
    final path = p.join(outDir, f.name);
    final file = File(path);
    if (file.existsSync() && !force) {
      skipped.add(path);
      continue;
    }
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(f.content);
    written.add(path);
  }
  return ScaffoldWriteResult(written, skipped);
}
