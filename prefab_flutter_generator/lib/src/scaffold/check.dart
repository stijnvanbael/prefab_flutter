import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import 'names.dart';
import 'openapi_document.dart' show ScaffoldException;
import 'scaffold_model.dart';

/// The Dart sources of a models folder, by path relative to it.
typedef ModelSources = Map<String, String>;

/// Reads the hand-written Dart files of [dir], recursively. Generated files
/// (`.g.dart`, `.prefab.dart`, ...) are left out.
ModelSources readModelSources(String dir) {
  final directory = Directory(dir);
  if (!directory.existsSync()) {
    throw ScaffoldException(
      'Folder not found: $dir. Pass the folder of your models with --out.',
    );
  }
  final sources = <String, String>{};
  final files = directory
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) =>
          f.path.endsWith('.dart') &&
          !RegExp(r'\.(g|prefab|freezed)\.dart$').hasMatch(f.path))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    sources[p.relative(f.path, from: dir)] = f.readAsStringSync();
  }
  return sources;
}

/// What differs between the annotated models and an OpenAPI document.
class DriftReport {
  DriftReport(this.differences);

  /// One entry per entity (or per class of a named operation's parameters, or
  /// per file); the messages say what differs, the document being the
  /// reference.
  final Map<String, List<String>> differences;

  bool get hasDrift => differences.isNotEmpty;

  int get count => differences.values.fold(0, (n, l) => n + l.length);

  /// The report as printed by `scaffold --check`.
  String format() {
    if (!hasDrift) return 'The models match the document.';
    final b = StringBuffer();
    for (final e in differences.entries) {
      b.writeln(e.key);
      for (final d in e.value) {
        b.writeln('  - $d');
      }
    }
    b.write('${count == 1 ? '1 difference' : '$count differences'} between '
        'the models and the document.');
    return b.toString();
  }
}

/// Compares the entities derived from a document ([result]) with the
/// annotated Dart [sources], without writing anything. Reports fields,
/// operations and parameters that differ, and entities that exist on one side
/// only. With [complete] `false` (the check was limited with `--only`),
/// models that are not in [result] are not reported.
///
/// Labels, validators, widgets and other annotations are not compared: they
/// are yours to change (decision-3).
DriftReport checkDrift(
  ScaffoldResult result,
  ModelSources sources, {
  bool complete = true,
}) {
  final model = _readModels(sources);
  final differences = <String, List<String>>{};
  void report(String where, String message) =>
      (differences[where] ??= []).add(message);

  // Match entities by class name, then by their path.
  final matched = <ScaffoldEntity, _ModelEntity>{};
  final unmatched = [...model.entities];
  for (final e in result.entities) {
    final byName = unmatched.where((m) => m.className == e.className);
    final byPath = unmatched.where((m) => m.path == e.pathSegment);
    final m = byName.firstOrNull ?? byPath.firstOrNull;
    if (m == null) {
      report(e.className,
          'is in the document (${e.collectionPath}) but has no model');
      continue;
    }
    unmatched.remove(m);
    matched[e] = m;
  }
  if (complete) {
    for (final m in unmatched) {
      report(m.className,
          'is a model (${m.file}) but is not in the document');
    }
  }

  for (final entry in matched.entries) {
    final e = entry.key;
    final m = entry.value;
    final where = m.className == e.className
        ? e.className
        : '${e.className} (model ${m.className})';
    void r(String message) => report(where, message);

    if (m.path != e.pathSegment) {
      r('path is ${e.collectionPath}, but the model says "${m.path}"');
    }
    if (m.paged != (e.paged != false)) {
      r(e.paged == false
          ? 'the list answers a plain array, but the model is paged'
          : 'the list answers a page, but the model has paged: false');
    }
    final parent = e.parent;
    if (parent != null) {
      final expected = matched[parent]?.className ?? parent.className;
      if (m.parent == null) {
        r('is nested under ${parent.collectionPath}, but the model has no '
            '@Parent');
      } else if (m.parent != expected) {
        r('is nested under $expected, but the model has @Parent(${m.parent})');
      }
    } else if (m.parent != null) {
      r('is not nested in the document, but the model has '
          '@Parent(${m.parent})');
    }
    _flag(r, 'create (POST ${e.collectionPath})', e.hasCreate, m.create,
        '@Create');
    _flag(r, 'update (PUT or PATCH on the item path)', e.hasUpdate, m.update,
        '@Update');
    _flag(r, 'delete (DELETE on the item path)', e.hasDelete, m.delete,
        '@Delete');
    _flag(r, 'an event stream (GET ${e.collectionPath}/stream)', e.streaming,
        m.streaming, '@Streaming');

    _compareFields(e.fields, m.fields, r);

    final named = {for (final o in e.operations) o.path: o};
    for (final o in e.operations) {
      final mo = m.operations[o.path];
      if (mo == null) {
        r('operation ${o.method.toUpperCase()} ${e.collectionPath}/{id}/'
            '${o.path} is in the document, but the model has no '
            '@Update(path: ${dartString(o.path)})');
        continue;
      }
      final params = o.parameters;
      if (params == null && mo.parameters != null) {
        r('operation ${o.path} has no request body in the document, but the '
            'model has parameters: ${mo.parameters}');
      } else if (params != null && mo.parameters == null) {
        r('operation ${o.path} has a request body in the document, but the '
            'model has no parameters class');
      } else if (params != null) {
        final pc = model.classes[mo.parameters];
        if (pc == null) {
          r('operation ${o.path}: the parameters class ${mo.parameters} is '
              'not in ${p.basename(m.file)} or another model file');
        } else {
          _compareFields(params.fields, pc.fields,
              (msg) => r('operation ${o.path}, parameters ${pc.name}: $msg'));
        }
      }
    }
    for (final path in m.operations.keys) {
      if (!named.containsKey(path)) {
        r('the model has @Update(path: ${dartString(path)}), but the '
            'document has no such operation');
      }
    }
  }
  return DriftReport(differences);
}

void _flag(void Function(String) r, String what, bool inDocument,
    bool inModel, String annotation) {
  if (inDocument && !inModel) {
    r('the document has $what, but the model has no $annotation');
  } else if (!inDocument && inModel) {
    r('the model has $annotation, but the document has no $what');
  }
}

void _compareFields(
  List<ScaffoldField> derived,
  List<_ModelField> fields,
  void Function(String) r,
) {
  final byJson = {for (final f in fields) f.jsonName: f};
  for (final d in derived) {
    final f = byJson.remove(d.jsonName);
    if (f == null) {
      r('property ${d.jsonName} (${d.dartType}) is in the document, but not '
          'in the model');
      continue;
    }
    if (!_sameType(d, f.type)) {
      r('${f.dartName}: the document says ${d.type}, the model says '
          '${f.type}');
    } else if (d.isNullable != f.nullable) {
      r(d.isNullable
          ? '${f.dartName}: nullable in the document, but not in the model'
          : '${f.dartName}: required and not nullable in the document, but '
              'nullable in the model');
    }
  }
  for (final f in byJson.values) {
    r('field ${f.dartName} (${f.type}${f.nullable ? '?' : ''}) is in the '
        'model, but not in the document');
  }
}

const _primitives = {'String', 'int', 'double', 'num', 'bool', 'DateTime'};

/// Whether the model's [type] can hold what the document declares. The
/// types of objects, arrays and enums may be replaced by your own classes
/// and enums (the names are yours), so they are compared loosely.
bool _sameType(ScaffoldField d, String type) {
  final t = type.replaceAll(' ', '');
  if (d.type.replaceAll(' ', '') == t) return true;
  if (d.type == 'Object') return true;
  if (t == 'num' && (d.type == 'int' || d.type == 'double')) return true;
  if (d.enumType != null || (d.classType != null && !d.isList)) {
    return !_primitives.contains(t) && !t.contains('<');
  }
  if (d.type.startsWith('List<')) {
    if (!t.startsWith('List<')) return false;
    final inner = d.type.substring(5, d.type.length - 1);
    return !_primitives.contains(inner);
  }
  if (d.type.startsWith('Map<')) return !_primitives.contains(t);
  return false;
}

// ---------------------------------------------------------------------------
// The models, read from the unresolved syntax tree.

class _ModelField {
  _ModelField(this.jsonName, this.dartName, this.type, this.nullable);

  final String jsonName;
  final String dartName;

  /// The type source without `?`.
  final String type;
  final bool nullable;
}

class _ModelOperation {
  _ModelOperation(this.parameters);

  /// The class named in `parameters:`.
  final String? parameters;
}

class _ModelClass {
  _ModelClass(this.name, this.file, this.fields);

  final String name;
  final String file;
  final List<_ModelField> fields;
}

class _ModelEntity {
  _ModelEntity(this.className, this.file, this.path, this.fields);

  final String className;
  final String file;
  final String path;
  final List<_ModelField> fields;
  bool paged = true;
  bool create = false;
  bool update = false;
  bool delete = false;
  bool streaming = false;
  String? parent;
  final operations = <String, _ModelOperation>{};
}

class _Models {
  final entities = <_ModelEntity>[];
  final classes = <String, _ModelClass>{};
}

String _annotationName(Annotation a) {
  final n = a.name;
  return n is PrefixedIdentifier ? n.identifier.name : n.name;
}

Expression? _argument(Annotation a, String name) {
  for (final arg in a.arguments?.arguments ?? const <Expression>[]) {
    if (arg is NamedExpression && arg.name.label.name == name) {
      return arg.expression;
    }
  }
  return null;
}

String? _stringArgument(Annotation a, String name) {
  final e = _argument(a, name);
  return e is StringLiteral ? e.stringValue : null;
}

_Models _readModels(ModelSources sources) {
  final models = _Models();
  for (final source in sources.entries) {
    final unit =
        parseString(content: source.value, throwIfDiagnostics: false).unit;
    for (final declaration in unit.declarations) {
      if (declaration is! ClassDeclaration) continue;
      // ignore: deprecated_member_use
      final name = declaration.name.lexeme;
      final annotations = declaration.metadata;
      final rename = _fieldRename(annotations);
      final fields = <_ModelField>[];
      String? parent;
      // ignore: deprecated_member_use
      for (final member in declaration.members) {
        if (member is! FieldDeclaration || member.isStatic) continue;
        final type = member.fields.type;
        if (type == null) continue;
        final source = type.toSource();
        final nullable = source.endsWith('?');
        final dartType = nullable ? source.substring(0, source.length - 1) : source;
        String? jsonName;
        var ignored = false;
        for (final a in member.metadata) {
          final n = _annotationName(a);
          if (n == 'JsonKey') {
            jsonName = _stringArgument(a, 'name') ?? jsonName;
            final from = _argument(a, 'includeFromJson');
            final to = _argument(a, 'includeToJson');
            if ((from is BooleanLiteral && !from.value) &&
                (to is BooleanLiteral && !to.value)) {
              ignored = true;
            }
          } else if (n == 'Parent') {
            final arg = a.arguments?.arguments.firstOrNull;
            if (arg is SimpleIdentifier) parent = arg.name;
          }
        }
        if (ignored) continue;
        for (final v in member.fields.variables) {
          final dartName = v.name.lexeme;
          fields.add(_ModelField(
              jsonName ?? rename(dartName), dartName, dartType, nullable));
        }
      }
      models.classes[name] = _ModelClass(name, source.key, fields);

      final entity = annotations
          .where((a) => _annotationName(a) == 'Entity')
          .firstOrNull;
      if (entity == null) continue;
      final m = _ModelEntity(name, source.key,
          _stringArgument(entity, 'path') ?? pluralizeKebab(name), fields)
        ..parent = parent;
      final paged = _argument(entity, 'paged');
      if (paged is BooleanLiteral) m.paged = paged.value;
      for (final a in annotations) {
        switch (_annotationName(a)) {
          case 'Create':
            m.create = true;
          case 'Delete':
            m.delete = true;
          case 'Streaming':
            m.streaming = true;
          case 'Update':
            final path = _stringArgument(a, 'path');
            if (path == null) {
              m.update = true;
            } else {
              final params = _argument(a, 'parameters');
              m.operations[path] = _ModelOperation(
                  params is SimpleIdentifier ? params.name : null);
            }
        }
      }
      models.entities.add(m);
    }
  }
  return models;
}

/// The JSON name of a Dart field name under `@JsonSerializable(fieldRename:)`.
String Function(String) _fieldRename(NodeList<Annotation> annotations) {
  for (final a in annotations) {
    if (_annotationName(a) != 'JsonSerializable') continue;
    final e = _argument(a, 'fieldRename');
    final style = e is PrefixedIdentifier
        ? e.identifier.name
        : e is PropertyAccess
            ? e.propertyName.name
            : null;
    switch (style) {
      case 'snake':
        return snakeCase;
      case 'kebab':
        return (n) => words(n).join('-');
      case 'pascal':
        return pascalCase;
      case 'screamingSnake':
        return (n) => words(n).join('_').toUpperCase();
    }
  }
  return (n) => n;
}
