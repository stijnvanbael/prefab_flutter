import 'names.dart';
import 'openapi_document.dart';
import 'scaffold_model.dart';

/// Query parameters of the list operation that are not filters.
const _listParameters = {'page', 'size', 'sort', 'q', 'field', 'search'};

/// Derives the entities of an OpenAPI document, following the table of
/// decision-3: collections and their `{id}` item paths become entities, the
/// schemas their fields, and the operations the `@Create`, `@Update` and
/// `@Delete` annotations.
///
/// With [only] (class names or path segments, case-insensitive) just those
/// entities and their parents are returned.
ScaffoldResult deriveModels(OpenApiDocument doc, {Set<String> only = const {}}) {
  final deriver = _Deriver(doc);
  final result = deriver.derive();
  if (only.isEmpty) return result;
  final wanted = only.map((n) => n.toLowerCase()).toSet();
  final selected = <ScaffoldEntity>{};
  for (final e in result.entities) {
    if (wanted.contains(e.className.toLowerCase()) ||
        wanted.contains(e.pathSegment.toLowerCase()) ||
        wanted.contains(e.collectionPath.toLowerCase())) {
      for (ScaffoldEntity? a = e; a != null; a = a.parent) {
        selected.add(a);
      }
    }
  }
  final unknown = wanted.where((w) => !result.entities.any((e) =>
      e.className.toLowerCase() == w ||
      e.pathSegment.toLowerCase() == w ||
      e.collectionPath.toLowerCase() == w));
  if (unknown.isNotEmpty) {
    throw ScaffoldException(
      'No entity named ${unknown.join(', ')} in the document. Found: '
      '${result.entities.map((e) => e.className).join(', ')}.',
    );
  }
  final entities = [
    for (final e in result.entities)
      if (selected.contains(e)) e,
  ];
  final used = {for (final e in entities) ...e.sharedEnums};
  return ScaffoldResult(
    entities,
    [for (final e in result.sharedEnums) if (used.contains(e)) e],
    result.notes,
  );
}

class _Collection {
  _Collection(this.path);

  final String path;
  String? itemPath;
  _Collection? parent;
  String? parentParam;
  final operations = <String, String>{}; // name -> item path + method key
  String? streamPath;
}

class _Deriver {
  _Deriver(this.doc);

  final OpenApiDocument doc;
  final notes = <String>[];
  final sharedEnums = <String, ScaffoldEnum>{};
  late final Map<String, Map<String, Object?>> paths = doc.paths;

  static bool _isParam(String s) => s.startsWith('{') && s.endsWith('}');
  static List<String> _segments(String p) =>
      p.split('/').where((s) => s.isNotEmpty).toList();
  static String _join(Iterable<String> s) => '/${s.join('/')}';
  static String _unwrap(String s) => s.substring(1, s.length - 1);

  /// A path with its parameter names erased: SpringDoc names the id of
  /// `/suppliers/{id}` and of `/suppliers/{supplierId}/contacts` differently.
  static String _norm(String path) =>
      _join(_segments(path).map((s) => _isParam(s) ? '{}' : s));

  Map<String, Object?>? _operation(String path, String method) =>
      doc.deref(paths[path]?[method]);

  ScaffoldResult derive() {
    final collections = _findCollections();
    final entities = <_Collection, ScaffoldEntity>{};
    final usedNames = <String>{};
    final ordered = collections.values.toList()
      ..sort((a, b) => _segments(a.path).length != _segments(b.path).length
          ? _segments(a.path).length.compareTo(_segments(b.path).length)
          : a.path.compareTo(b.path));
    for (final c in ordered) {
      ScaffoldEntity? parent;
      if (c.parent != null) {
        parent = entities[c.parent];
        if (parent == null) {
          notes.add('Skipped ${c.path}: its parent ${c.parent!.path} is not '
              'an entity.');
          continue;
        }
      } else if (_segments(c.path).any(_isParam)) {
        notes.add('Skipped ${c.path}: the path has parameters, but no parent '
            'collection with an item path.');
        continue;
      }
      final entity = _buildEntity(c, parent, usedNames);
      if (entity != null) entities[c] = entity;
    }
    final list = entities.values.toList();
    return ScaffoldResult(list, sharedEnums.values.toList(), notes);
  }

  /// Finds the collections (`/products`), their item paths (`/products/{id}`),
  /// parents, named operations and event streams.
  Map<String, _Collection> _findCollections() {
    final collections = <String, _Collection>{};
    final itemPaths = <String>{};
    for (final p in paths.keys) {
      final s = _segments(p);
      if (s.length >= 2 && _isParam(s.last) && !_isParam(s[s.length - 2])) {
        itemPaths.add(p);
        final path = _join(s.take(s.length - 1));
        (collections[path] ??= _Collection(path)).itemPath = p;
      }
    }
    // A read-only collection has no item path, only a list.
    for (final p in paths.keys) {
      final s = _segments(p);
      if (s.isEmpty || _isParam(s.last) || collections.containsKey(p)) continue;
      final get = _operation(p, 'get');
      final schema = doc.responseSchema(get);
      if (schema != null && _listItems(schema) != null) {
        collections[p] = _Collection(p);
      }
    }
    final byPath = {for (final c in collections.values) _norm(c.path): c};
    for (final c in collections.values) {
      final s = _segments(c.path);
      if (s.length >= 3 && _isParam(s[s.length - 2])) {
        final parent = byPath[_norm(_join(s.take(s.length - 2)))];
        if (parent?.itemPath != null &&
            _norm(parent!.itemPath!) == _norm(_join(s.take(s.length - 1)))) {
          c.parent = parent;
          c.parentParam = _unwrap(s[s.length - 2]);
        }
      }
    }
    for (final p in paths.keys) {
      if (collections.containsKey(p)) continue;
      final s = _segments(p);
      if (s.length >= 2 && !_isParam(s.last)) {
        // `GET /products/stream`: the event stream of @Streaming.
        final owner = byPath[_norm(_join(s.take(s.length - 1)))];
        if (owner != null && doc.answersEventStream(_operation(p, 'get'))) {
          owner.streamPath = p;
          continue;
        }
      }
      if (s.length >= 3 && !_isParam(s.last) && _isParam(s[s.length - 2])) {
        // `POST /products/{id}/discount`: a named operation.
        final owner = byPath[_norm(_join(s.take(s.length - 2)))];
        if (owner?.itemPath != null &&
            _norm(owner!.itemPath!) == _norm(_join(s.take(s.length - 1)))) {
          final method = ['post', 'put', 'patch']
              .where((m) => _operation(p, m) != null)
              .firstOrNull;
          if (method != null) owner.operations[s.last] = '$p $method';
        }
      }
    }
    return collections;
  }

  Schema? _listItems(Schema list) {
    if (list.type == 'array') return list.items;
    final content = list.properties['content'];
    if (content != null && content.type == 'array') return content.items;
    return null;
  }

  ScaffoldEntity? _buildEntity(
    _Collection c,
    ScaffoldEntity? parent,
    Set<String> usedNames,
  ) {
    final item = c.itemPath;
    final listOp = _operation(c.path, 'get');
    final listSchema = doc.responseSchema(listOp);
    final listItem = listSchema == null ? null : _listItems(listSchema);
    final createOp = _operation(c.path, 'post');
    final updateOp = item == null
        ? null
        : (_operation(item, 'put') ?? _operation(item, 'patch'));
    final create = doc.requestSchema(createOp);
    final update = doc.requestSchema(updateOp);
    final read = (item == null
            ? null
            : doc.responseSchema(_operation(item, 'get'))) ??
        listItem ??
        doc.responseSchema(createOp) ??
        create;
    if (read == null) {
      notes.add('Skipped ${c.path}: no response or request schema found.');
      return null;
    }

    final segment = _segments(c.path).last;
    final name = className(read.refName ?? singular(segment));
    if (!usedNames.add(name)) {
      notes.add('Skipped ${c.path}: another path already produced $name.');
      return null;
    }

    final itemParam = item == null ? null : _unwrap(_segments(item).last);
    final props = {
      'read': read.properties,
      'create': create?.properties ?? const <String, Schema>{},
      'update': update?.properties ?? const <String, Schema>{},
    };
    String? idProp;
    for (final candidate in [itemParam, 'id']) {
      if (candidate != null &&
          props.values.any((m) => m.containsKey(candidate))) {
        idProp = candidate;
        break;
      }
    }
    final idType = _idType(c, item, idProp, props['read']!);
    final entity = ScaffoldEntity(
      className: name,
      collectionPath: c.path,
      pathSegment: segment,
      idType: idType,
    )
      ..idParam = itemParam ?? 'id'
      ..parent = parent
      ..parentParam = c.parentParam
      ..hasCreate = createOp != null
      ..hasUpdate = updateOp != null
      ..hasDelete = item != null && _operation(item, 'delete') != null
      ..streaming = c.streamPath != null
      ..description = read.description;
    if (listSchema != null) {
      entity.paged = listSchema.type == 'array' ? false : null;
    }

    final queryParams = {
      for (final p in doc.parameters(paths[c.path] ?? const {}, listOp))
        if (p['in'] == 'query') p['name'] as String: p,
    };
    final sortFields = _sortFields(queryParams['sort']);

    // The id, the version and the parent come first.
    final idField = ScaffoldField(
      jsonName: idProp ?? 'id',
      dartName: camelCase(idProp ?? 'id'),
      type: idType,
    )..isId = true;
    entity.fields.add(idField);
    ScaffoldField? versionField;
    final versionSchema = props.values
        .map((m) => m['version'])
        .whereType<Schema>()
        .firstOrNull;
    if (versionSchema != null && versionSchema.type == 'integer') {
      versionField = ScaffoldField(
          jsonName: 'version', dartName: 'version', type: 'int')
        ..isVersion = true;
      entity.fields.add(versionField);
    }
    if (parent != null) {
      entity.fields.add(ScaffoldField(
        jsonName: c.parentParam!,
        dartName: camelCase(c.parentParam!),
        type: parent.idType,
        isRequired: true,
        isNullable: false,
      )..parent = parent);
    }
    final special = {
      if (idProp != null) idProp,
      if (versionField != null) 'version',
      if (parent != null) c.parentParam!,
    };

    final names = <String>{
      ...props['read']!.keys,
      ...props['create']!.keys,
      ...props['update']!.keys,
    }..removeAll(special);
    final hasRequests = create != null || update != null;
    final usedDartNames = {for (final f in entity.fields) f.dartName};
    for (final key in names) {
      final inRead = props['read']!.containsKey(key);
      final inCreate = props['create']!.containsKey(key);
      final inUpdate = props['update']!.containsKey(key);
      final schema =
          props['read']![key] ?? props['create']![key] ?? props['update']![key]!;
      final required = inRead
          ? read.required.contains(key)
          : (create ?? update)!.required.contains(key);
      final field = _field(
        entity,
        key,
        schema,
        required: required,
        requiredInRequest: (inCreate || inUpdate) &&
            (!inCreate || create!.required.contains(key)) &&
            (!inUpdate || update!.required.contains(key)),
      );
      if (usedDartNames.contains(field.dartName)) {
        notes.add('${entity.className}: property "$key" skipped, its Dart '
            'name ${field.dartName} is taken.');
        continue;
      }
      usedDartNames.add(field.dartName);

      if (field.supported) {
        field.readOnly = schema.readOnly ||
            (hasRequests && !inCreate && !inUpdate && inRead);
        if (field.readOnly) {
          field.validators.clear();
          field.widget = null;
        } else if (create != null && update != null) {
          if (inCreate && !inUpdate) field.formModes = {'create'};
          if (inUpdate && !inCreate) field.formModes = {'update'};
        }
        field.sortable = sortFields.contains(key);
        field.filterable = _isFilterable(field, key, queryParams);
      } else {
        notes.add('${entity.className}.${field.dartName} '
            '(${schema.type ?? 'any'}) is kept in the model for JSON but has '
            'no @Field: it is not shown in the screens.');
      }
      entity.fields.add(field);
    }

    for (final e in c.operations.entries) {
      final parts = e.value.split(' ');
      final op = _operation(parts[0], parts[1]);
      final body = doc.requestSchema(op);
      ScaffoldParameters? parameters;
      if (body != null && body.properties.isNotEmpty) {
        final paramName = '$name${className(e.key)}Parameters';
        parameters = ScaffoldParameters(paramName, [
          for (final p in body.properties.entries)
            _field(
              entity,
              p.key,
              p.value,
              required: body.required.contains(p.key),
              requiredInRequest: body.required.contains(p.key),
            ),
        ]);
      }
      entity.operations.add(ScaffoldOperation(e.key, parts[1], parameters));
      if (parts[1] != 'post') {
        notes.add('${entity.className}.${e.key} is a ${parts[1].toUpperCase()} '
            'operation; set PrefabBackend.operationMethod to '
            "'${parts[1].toUpperCase()}' (the presets use POST).");
      }
    }
    return entity;
  }

  String _idType(_Collection c, String? item, String? idProp,
      Map<String, Schema> read) {
    Schema? schema;
    if (item != null) {
      final name = _unwrap(_segments(item).last);
      final p = doc
          .parameters(paths[item] ?? const {}, _operation(item, 'get'))
          .where((p) => p['name'] == name && p['in'] == 'path')
          .firstOrNull;
      schema = Schema.resolve(doc, p?['schema']);
    }
    schema ??= idProp == null ? null : read[idProp];
    switch (schema?.type) {
      case 'integer':
        return 'int';
      case 'string':
        return 'String';
    }
    if (schema != null) {
      notes.add('${c.path}: the id has type ${schema.type}; using String.');
    }
    return 'String';
  }

  /// The property names the `sort` parameter lists, if it lists any.
  Set<String> _sortFields(Map<String, Object?>? sort) {
    final schema = Schema.resolve(doc, sort?['schema']);
    if (schema == null) return {};
    final values = [
      ...schema.enumValues,
      if (schema.type == 'array') ...?schema.items?.enumValues,
    ];
    return {for (final v in values) '$v'.split(',').first};
  }

  bool _isFilterable(
    ScaffoldField field,
    String key,
    Map<String, Map<String, Object?>> query,
  ) {
    if (_listParameters.contains(key)) return false;
    final plainType = field.enumType != null ||
        const {'String', 'bool', 'DateTime'}.contains(field.type);
    if (!plainType) return false;
    return query.containsKey(key) ||
        (field.type == 'DateTime' &&
            (query.containsKey('${key}From') || query.containsKey('${key}To')));
  }

  /// Maps one property to a field: type, validators and widget. `required`
  /// is the document's `required` (Dart constructor), `requiredInRequest` adds
  /// `Validator.required` to the form.
  ScaffoldField _field(
    ScaffoldEntity entity,
    String key,
    Schema schema, {
    required bool required,
    required bool requiredInRequest,
  }) {
    final mapped = _mapType(entity, schema, '${entity.className}${pascalCase(key)}');
    final field = ScaffoldField(
      jsonName: key,
      dartName: camelCase(key),
      type: mapped.type,
      description: schema.description,
    )
      ..enumType = mapped.enumType
      ..supported = mapped.supported;
    if (!mapped.supported) {
      // The UI cannot edit the value: never required, so a create without it
      // is possible.
      field
        ..isRequired = false
        ..isNullable = true;
      return field;
    }
    field
      ..isRequired = required && !schema.allowsNull
      ..isNullable = !required || schema.allowsNull;
    _validatorsAndWidget(field, schema, requiredInRequest && field.type != 'bool');
    return field;
  }

  void _validatorsAndWidget(ScaffoldField field, Schema s, bool required) {
    final v = field.validators;
    if (required) v.add('Validator.required');
    if (field.type == 'String') {
      if (s.format == 'email') v.add('Validator.email');
      if (s.format == 'uri' || s.format == 'url') v.add('Validator.url');
      if (s.minLength != null) v.add('Validator.minLength(${s.minLength})');
      if (s.maxLength != null) v.add('Validator.maxLength(${s.maxLength})');
      if (s.pattern != null) {
        v.add('Validator.pattern(${dartString(s.pattern!, preferRaw: true)})');
      }
      if (s.format == 'password') {
        field.widget = 'password';
      } else if (s.format == 'textarea' || (s.maxLength ?? 0) > 255) {
        field.widget = 'multilineText';
      }
    } else if (field.type == 'int' || field.type == 'double') {
      final exclusiveZero = (s.minimum == 0 && s.minimumIsExclusive) ||
          s.exclusiveMinimum == 0;
      if (exclusiveZero) {
        v.add('Validator.positive');
      } else if (s.minimum == 0 && s.exclusiveMinimum == null) {
        v.add('Validator.nonNegative');
      } else if (s.minimum != null) {
        v.add('Validator.min(${_number(s.minimum!)})');
      } else if (s.exclusiveMinimum != null) {
        v.add('Validator.min(${_number(s.exclusiveMinimum!)})');
      }
      if (s.maximum != null) v.add('Validator.max(${_number(s.maximum!)})');
    }
  }

  String _number(num n) => n == n.toInt() ? '${n.toInt()}' : '$n';

  ({String type, bool supported, ScaffoldEnum? enumType}) _mapType(
    ScaffoldEntity entity,
    Schema s,
    String enumHint,
  ) {
    final values = s.enumValues;
    if (values.isNotEmpty && values.every((v) => v is String)) {
      final json = [for (final v in values) v as String];
      final ScaffoldEnum e;
      if (s.refName != null) {
        e = sharedEnums.putIfAbsent(
            s.refName!, () => ScaffoldEnum(className(s.refName!), json));
        entity.sharedEnums.add(e);
      } else {
        e = entity.enums.firstWhere(
          (x) => x.name == enumHint,
          orElse: () {
            final created = ScaffoldEnum(enumHint, json);
            entity.enums.add(created);
            return created;
          },
        );
      }
      return (type: e.name, supported: true, enumType: e);
    }
    switch (s.type) {
      case 'integer':
        return (type: 'int', supported: true, enumType: null);
      case 'number':
        return (type: 'double', supported: true, enumType: null);
      case 'boolean':
        return (type: 'bool', supported: true, enumType: null);
      case 'string':
        final dateTime = s.format == 'date-time' || s.format == 'date';
        return (
          type: dateTime ? 'DateTime' : 'String',
          supported: true,
          enumType: null,
        );
      case 'array':
        final item = s.items;
        final inner = item == null
            ? null
            : _mapType(entity, item, '${enumHint}Item');
        return (
          type: 'List<${inner?.type ?? 'Object'}>',
          supported: false,
          enumType: null,
        );
      case 'object':
        return (
          type: 'Map<String, dynamic>',
          supported: false,
          enumType: null,
        );
    }
    return (type: 'Object', supported: false, enumType: null);
  }
}
