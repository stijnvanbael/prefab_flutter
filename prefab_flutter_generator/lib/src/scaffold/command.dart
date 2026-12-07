import 'dart:io' as io;

import 'scaffold.dart';
// Loaded only by --check: it needs the analyzer, which the other options do
// not (the command starts faster without it).
import 'check.dart' deferred as check;

const _usage = '''
Writes annotated Dart models (@Entity, @Field, @Create, ...) from an OpenAPI
document, once. The files are yours afterwards: the command never overwrites
a file that exists, unless you pass --force.

Usage: dart run prefab_flutter_generator:scaffold <file-or-url> [options]

  <file-or-url>   An OpenAPI 3 document (JSON or YAML), a file or an http(s)
                  URL, for example http://localhost:8080/v3/api-docs
  --out <dir>     Where to write the models (default: lib/models)
  --only <names>  Only these entities (comma separated class names or path
                  segments), and their parents
  --dry-run       Print what would be written, write nothing
  --check         Write nothing; compare the models in --out with the document
                  and list the entities, fields, operations and parameters
                  that differ. Exit code 1 when they differ
  --force         Overwrite files that exist
  -h, --help      Show this help

Run it in the root of your package. Then run: dart run build_runner build''';

/// Runs the scaffold command; returns the exit code. [output] and [errors] stand in
/// for stdout and stderr.
Future<int> runScaffoldCommand(
  List<String> args, {
  StringSink? output,
  StringSink? errors,
}) async {
  final stdout = output ?? io.stdout;
  final stderr = errors ?? io.stderr;
  String? source;
  var out = 'lib/models';
  var only = <String>{};
  var dryRun = false;
  var force = false;
  var checkOnly = false;
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '--help' || a == '-h') {
      stdout.writeln(_usage);
      return 0;
    } else if (a == '--dry-run') {
      dryRun = true;
    } else if (a == '--force') {
      force = true;
    } else if (a == '--check') {
      checkOnly = true;
    } else if ((a == '--out' || a == '--only') && i + 1 < args.length) {
      final value = args[++i];
      if (a == '--out') {
        out = value;
      } else {
        only = _names(value);
      }
    } else if (a.startsWith('--out=')) {
      out = a.substring(6);
    } else if (a.startsWith('--only=')) {
      only = _names(a.substring(7));
    } else if (!a.startsWith('-') && source == null) {
      source = a;
    } else {
      stderr.writeln('Unknown argument: $a\n\n$_usage');
      return 64;
    }
  }
  if (source == null) {
    stderr.writeln(_usage);
    return 64;
  }
  if (checkOnly && (force || dryRun)) {
    stderr.writeln('--check writes nothing: do not combine it with --force '
        'or --dry-run.');
    return 64;
  }
  try {
    final scaffold = scaffoldModels(
      await readOpenApiDocument(source),
      only: only,
    );
    if (checkOnly) {
      await check.loadLibrary();
      final report = check.checkDrift(
        scaffold.result,
        check.readModelSources(out),
        complete: only.isEmpty,
      );
      stdout.writeln(report.format());
      return report.hasDrift ? 1 : 0;
    }
    for (final note in scaffold.result.notes) {
      stderr.writeln('note: $note');
    }
    if (dryRun) {
      for (final f in scaffold.files) {
        stdout.writeln('would write $out/${f.name}');
      }
      return 0;
    }
    final written = writeScaffold(scaffold.files, out, force: force);
    for (final path in written.written) {
      stdout.writeln('wrote $path');
    }
    for (final path in written.skipped) {
      stdout.writeln('kept $path (exists; use --force to overwrite)');
    }
    if (written.written.isNotEmpty) {
      stdout.writeln(
        'Add json_annotation to your dependencies and json_serializable to '
        'your dev_dependencies if they are missing, then run: '
        'dart run build_runner build',
      );
    }
  } on ScaffoldException catch (e) {
    stderr.writeln(e.message);
    return 1;
  }
  return 0;
}

Set<String> _names(String value) =>
    value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toSet();
