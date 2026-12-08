import 'dart:convert';

import 'package:yaml/yaml.dart';

/// Thrown when the scaffold command cannot read or use an OpenAPI document.
/// The message is meant for the user.
class ScaffoldException implements Exception {
  final String message;
  const ScaffoldException(this.message);

  @override
  String toString() => message;
}

/// An OpenAPI 3 document (JSON or YAML) with the helpers the scaffold command
/// needs: following `$ref`s and reading the pieces of an operation.
class OpenApiDocument {
  final Map<String, Object?> root;

  OpenApiDocument(this.root);

  /// Parses [text] as JSON, or as YAML when it is not JSON.
  factory OpenApiDocument.parse(String text) {
    final Object? data;
    try {
      data = text.trimLeft().startsWith('{')
          ? jsonDecode(text)
          : _plain(loadYaml(text));
    } on FormatException catch (e) {
      throw ScaffoldException('The document is neither JSON nor YAML: '
          '${e.message}');
    }
    if (data is! Map<String, Object?>) {
      throw const ScaffoldException('The document is not an OpenAPI object.');
    }
    final version = data['openapi'];
    if (version is! String || !version.startsWith('3')) {
      throw ScaffoldException(
        version == null
            ? 'The document has no "openapi" version; only OpenAPI 3 '
                'documents are supported (Swagger 2 is not).'
            : 'Unsupported OpenAPI version "$version"; only OpenAPI 3 is '
                'supported.',
      );
    }
    if (data['paths'] is! Map) {
      throw const ScaffoldException('The document has no "paths".');
    }
    return OpenApiDocument(data);
  }

  /// The `paths` object: path template to path item.
  Map<String, Map<String, Object?>> get paths => {
        for (final e in (root['paths'] as Map).entries)
          if (e.value is Map) '${e.key}': _stringKeyed(e.value as Map),
      };

  /// Follows `$ref`s of any object (a parameter, a request body, a schema)
  /// and returns the final object, or `null` when [node] is not an object or
  /// a reference cannot be resolved.
  Map<String, Object?>? deref(Object? node) {
    var current = node;
    for (var i = 0; i < 24; i++) {
      if (current is! Map) return null;
      final ref = current[r'$ref'];
      if (ref is! String) return _stringKeyed(current);
      current = lookup(ref);
    }
    return null;
  }

  /// The object a local reference (`#/components/schemas/Product`) points to.
  Object? lookup(String ref) {
    if (!ref.startsWith('#/')) return null;
    Object? current = root;
    for (final part in ref.substring(2).split('/')) {
      final key = part.replaceAll('~1', '/').replaceAll('~0', '~');
      if (current is! Map || !current.containsKey(key)) return null;
      current = current[key];
    }
    return current;
  }

  /// The parameters of an operation, including those of the path item, with
  /// their `$ref`s resolved.
  List<Map<String, Object?>> parameters(
    Map<String, Object?> pathItem,
    Map<String, Object?>? operation,
  ) {
    final result = <String, Map<String, Object?>>{};
    for (final list in [pathItem['parameters'], operation?['parameters']]) {
      if (list is! List) continue;
      for (final raw in list) {
        final p = deref(raw);
        if (p == null || p['name'] is! String) continue;
        result['${p['in']}:${p['name']}'] = p;
      }
    }
    return result.values.toList();
  }

  /// The schema of the request body of [operation], or `null`.
  Schema? requestSchema(Map<String, Object?>? operation) {
    final body = deref(operation?['requestBody']);
    return _contentSchema(body?['content']);
  }

  /// The schema of the first successful (2xx) response of [operation].
  Schema? responseSchema(Map<String, Object?>? operation) {
    final responses = operation?['responses'];
    if (responses is! Map) return null;
    final codes = responses.keys.map((k) => '$k').where((k) => k.startsWith('2')).toList()
      ..sort();
    for (final code in codes) {
      final response = deref(responses[code]);
      final schema = _contentSchema(response?['content']);
      if (schema != null) return schema;
    }
    return null;
  }

  /// Whether [operation] answers with a server-sent event stream.
  bool answersEventStream(Map<String, Object?>? operation) {
    final responses = operation?['responses'];
    if (responses is! Map) return false;
    for (final r in responses.values) {
      final content = deref(r)?['content'];
      if (content is Map && content.keys.any((k) => '$k'.contains('text/event-stream'))) {
        return true;
      }
    }
    return false;
  }

  Schema? _contentSchema(Object? content) {
    if (content is! Map) return null;
    String? key;
    for (final k in content.keys.map((k) => '$k')) {
      if (k == 'application/json') {
        key = k;
        break;
      }
      if (key == null && (k.contains('json') || k == '*/*')) key = k;
    }
    if (key == null) return null;
    final media = content[key];
    return media is Map ? Schema.resolve(this, media['schema']) : null;
  }
}

/// A schema with `$ref`s, `allOf` and the nullable spellings of OpenAPI 3.0
/// and 3.1 resolved. [refName] is the name of the component schema it came
/// from (`Product`), when there is one.
class Schema {
  Schema._(this._doc, this.node, this.refName, this.nullable);

  final OpenApiDocument _doc;
  final Map<String, Object?> node;
  final String? refName;

  /// Whether the schema itself allows `null` (`nullable: true`, a `null` type
  /// or a `null` alternative of `anyOf`/`oneOf`).
  final bool nullable;

  static Schema? resolve(OpenApiDocument doc, Object? raw, [int depth = 0]) {
    if (raw is! Map || depth > 24) return null;
    var node = _stringKeyed(raw);
    String? name;
    var nullable = false;
    for (var i = 0; node[r'$ref'] is String; i++) {
      if (i > 24) return null;
      final ref = node[r'$ref'] as String;
      name = ref.split('/').last;
      final target = doc.lookup(ref);
      if (target is! Map) return null;
      node = _stringKeyed(target);
    }
    if (node['nullable'] == true) nullable = true;

    // anyOf / oneOf with one real alternative and `null`: that alternative.
    for (final key in ['anyOf', 'oneOf']) {
      final alternatives = node[key];
      if (alternatives is! List) continue;
      final real = <Object?>[];
      for (final a in alternatives) {
        final resolved = a is Map ? doc.deref(a) : null;
        if (resolved != null && resolved['type'] == 'null') {
          nullable = true;
        } else {
          real.add(a);
        }
      }
      if (real.length == 1) {
        final inner = resolve(doc, real.single, depth + 1);
        if (inner == null) return null;
        return Schema._(doc, inner.node, inner.refName ?? name,
            nullable || inner.nullable);
      }
    }

    // allOf: the properties and required lists of all parts, then this node.
    final allOf = node['allOf'];
    if (allOf is List) {
      final merged = <String, Object?>{};
      final properties = <String, Object?>{};
      final required = <Object?>[];
      for (final part in [...allOf, {...node}..remove('allOf')]) {
        final inner = resolve(doc, part, depth + 1);
        if (inner == null) continue;
        merged.addAll(inner.node);
        properties.addAll(inner._rawProperties);
        required.addAll(inner._requiredList);
        if (inner.nullable) nullable = true;
      }
      merged['properties'] = properties;
      merged['required'] = required;
      return Schema._(doc, merged, name, nullable);
    }
    return Schema._(doc, node, name, nullable);
  }

  Map<String, Object?> get _rawProperties {
    final p = node['properties'];
    return p is Map ? _stringKeyed(p) : const {};
  }

  List<Object?> get _requiredList {
    final r = node['required'];
    return r is List ? r : const [];
  }

  /// The schema type (`string`, `integer`, ...); for `type: [string, "null"]`
  /// the first type that is not `null`. An object without a type but with
  /// `properties` is an `object`.
  String? get type {
    final t = node['type'];
    if (t is String) return t == 'null' ? null : t;
    if (t is List) {
      return t.map((e) => '$e').where((e) => e != 'null').firstOrNull;
    }
    return _rawProperties.isNotEmpty ? 'object' : null;
  }

  /// Whether the schema allows `null` in any of the OpenAPI spellings.
  bool get allowsNull {
    final t = node['type'];
    return nullable || (t is List && t.contains('null'));
  }

  String? get format => node['format'] as String?;
  String? get title => node['title'] as String?;
  String? get description => node['description'] as String?;
  bool get readOnly => node['readOnly'] == true;
  bool get writeOnly => node['writeOnly'] == true;
  String? get pattern => node['pattern'] as String?;
  int? get minLength => (node['minLength'] as num?)?.toInt();
  int? get maxLength => (node['maxLength'] as num?)?.toInt();
  int? get minItems => (node['minItems'] as num?)?.toInt();
  num? get minimum => node['minimum'] as num?;
  num? get maximum => node['maximum'] as num?;

  /// Whether the lower bound is exclusive (OpenAPI 3.0 flag, or 3.1 number
  /// with the bound itself).
  bool get minimumIsExclusive => node['exclusiveMinimum'] == true;

  /// The 3.1 spelling: `exclusiveMinimum: 0`.
  num? get exclusiveMinimum =>
      node['exclusiveMinimum'] is num ? node['exclusiveMinimum'] as num : null;

  /// The values of `enum`, or an empty list.
  List<Object?> get enumValues {
    final e = node['enum'];
    return e is List ? e.where((v) => v != null).toList() : const [];
  }

  /// The element schema of an array.
  Schema? get items => Schema.resolve(_doc, node['items']);

  /// The properties in document order.
  Map<String, Schema> get properties => {
        for (final e in _rawProperties.entries)
          if (Schema.resolve(_doc, e.value) case final s?) e.key: s,
      };

  Set<String> get required => {for (final r in _requiredList) '$r'};
}

Map<String, Object?> _stringKeyed(Map<Object?, Object?> map) =>
    {for (final e in map.entries) '${e.key}': e.value};

Object? _plain(Object? node) {
  if (node is YamlMap) {
    return {for (final e in node.entries) '${e.key}': _plain(e.value)};
  }
  if (node is YamlList) return [for (final e in node) _plain(e)];
  return node;
}
