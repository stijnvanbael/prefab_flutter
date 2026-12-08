import '../core/format.dart';
import 'names.dart';
import 'scaffold_model.dart';

/// A file the scaffold command writes, by path relative to the output folder.
class ScaffoldFile {
  const ScaffoldFile(this.name, this.content);

  final String name;
  final String content;
}

const _header = '''
// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.
''';

/// The Dart sources of [result]: one file per entity (with its enums and the
/// parameter classes of its operations) and `enums.dart` for the enums that
/// are component schemas of the document.
List<ScaffoldFile> renderModels(ScaffoldResult result) => [
      for (final e in result.entities)
        ScaffoldFile(e.fileName, _formatted(e.fileName, _entityFile(e))),
      if (result.sharedEnums.isNotEmpty)
        ScaffoldFile('enums.dart', _formatted('enums.dart', _enumsFile(result))),
      if (result.sharedClasses.isNotEmpty)
        ScaffoldFile(
            'embedded.dart', _formatted('embedded.dart', _embeddedFile(result))),
    ];

String _formatted(String name, String source) => formatGenerated(source, name);

String _enumsFile(ScaffoldResult result) {
  final b = StringBuffer(_header)
    ..writeln()
    ..writeln("import 'package:json_annotation/json_annotation.dart';")
    ..writeln();
  for (final e in result.sharedEnums) {
    b.writeln(_enum(e));
  }
  return b.toString();
}

/// `embedded.dart`: the classes of the component object schemas.
String _embeddedFile(ScaffoldResult result) {
  final enums = {
    for (final c in result.sharedClasses) ...c.sharedEnums,
  };
  final b = StringBuffer(_header)
    ..writeln()
    ..writeln("import 'package:json_annotation/json_annotation.dart';")
    ..writeln();
  if (enums.isNotEmpty) {
    b
      ..writeln("import 'enums.dart';")
      ..writeln();
  }
  b
    ..writeln("part 'embedded.g.dart';")
    ..writeln();
  for (final c in result.sharedClasses) {
    for (final en in c.enums) {
      b.writeln(_enum(en));
    }
    for (final inner in c.classes) {
      b.writeln(_embeddedClass(inner));
    }
    b.writeln(_embeddedClass(c));
  }
  return b.toString();
}

String _enum(ScaffoldEnum e) {
  final b = StringBuffer('enum ${e.name} {\n');
  for (final v in e.values) {
    if (v.name != v.json) b.writeln('@JsonValue(${dartString(v.json)})');
    b.writeln('${v.name},');
  }
  b.writeln('}');
  return b.toString();
}

String _entityFile(ScaffoldEntity e) {
  final b = StringBuffer(_header)
    ..writeln()
    ..writeln("import 'package:json_annotation/json_annotation.dart';")
    ..writeln("import 'package:prefab_flutter/prefab_flutter.dart';")
    ..writeln();
  final relative = [
    if (e.sharedEnums.isNotEmpty) 'enums.dart',
    if (e.sharedClasses.isNotEmpty) 'embedded.dart',
    if (e.parent != null) e.parent!.fileName,
  ]..sort();
  for (final r in relative) {
    b.writeln("import '$r';");
  }
  if (relative.isNotEmpty) b.writeln();
  if (e.sharedEnums.isNotEmpty) {
    // The generated `.prefab.dart` imports only this file, so the enums of
    // the document's components must be visible through it.
    b
      ..writeln("export 'enums.dart';")
      ..writeln();
  }
  b
    ..writeln("part '${snakeCase(e.className)}.g.dart';")
    ..writeln();

  for (final en in e.enums) {
    b.writeln(_enum(en));
  }
  for (final c in e.classes) {
    b.writeln(_embeddedClass(c));
  }
  for (final op in e.operations) {
    final p = op.parameters;
    if (p != null) b.writeln(_parametersClass(p));
  }

  _docComment(b, e.description, '');
  b
    ..writeln('@JsonSerializable()')
    ..writeln(e.entityAnnotation);
  if (e.hasCreate) b.writeln('@Create()');
  if (e.hasUpdate) b.writeln('@Update()');
  if (e.hasDelete) b.writeln('@Delete()');
  if (e.streaming) b.writeln('@Streaming()');
  for (final op in e.operations) {
    final args = [
      'path: ${dartString(op.path)}',
      if (op.parameters != null) 'parameters: ${op.parameters!.name}',
    ];
    b.writeln('@Update(${args.join(', ')})');
  }
  b.writeln('class ${e.className} {');
  for (final f in e.fields) {
    _field(b, f);
  }
  b.writeln();
  b.write('${e.className}({');
  b.write(e.fields
      .map((f) => f.isRequired ? 'required this.${f.dartName}' : 'this.${f.dartName}')
      .join(', '));
  b.writeln('});');
  b
    ..writeln()
    ..writeln('factory ${e.className}.fromJson(Map<String, dynamic> json) =>')
    ..writeln('_\$${e.className}FromJson(json);')
    ..writeln('Map<String, dynamic> toJson() => _\$${e.className}ToJson(this);')
    ..writeln('}');
  return b.toString();
}

/// The class of an object property: JSON, a constructor and a `toString()`
/// that joins the values, which is how the screens show it.
String _embeddedClass(ScaffoldClass c) {
  final b = StringBuffer();
  _docComment(b, c.description, '');
  b
    ..writeln('@JsonSerializable()')
    ..writeln('class ${c.name} {');
  for (final f in c.fields) {
    _field(b, f);
  }
  b.writeln();
  b.write('const ${c.name}({');
  b.write(c.fields
      .map((f) => f.isRequired ? 'required this.${f.dartName}' : 'this.${f.dartName}')
      .join(', '));
  b
    ..writeln('});')
    ..writeln()
    ..writeln('factory ${c.name}.fromJson(Map<String, dynamic> json) =>')
    ..writeln('_\$${c.name}FromJson(json);')
    ..writeln('Map<String, dynamic> toJson() => _\$${c.name}ToJson(this);')
    ..writeln()
    ..writeln('@override')
    ..writeln('String toString() => '
        "[${c.fields.map(_summary).join(', ')}].nonNulls.join(', ');")
    ..writeln('}');
  return b.toString();
}

/// The expression that puts [f] into the one-line summary of its class.
String _summary(ScaffoldField f) {
  final access = f.isNullable ? '?' : '';
  if (f.enumType != null) return '${f.dartName}$access.name';
  if (f.isList) return "${f.dartName}$access.join(', ')";
  return f.dartName;
}

String _parametersClass(ScaffoldParameters p) {
  final b = StringBuffer()
    ..writeln('/// The parameters of an operation: a form with these fields opens,')
    ..writeln('/// and its JSON is the request body.')
    ..writeln('@JsonSerializable(createFactory: false)')
    ..writeln('class ${p.name} {');
  for (final f in p.fields) {
    _field(b, f);
  }
  b.write('const ${p.name}({');
  b.write(p.fields
      .map((f) => f.isRequired ? 'required this.${f.dartName}' : 'this.${f.dartName}')
      .join(', '));
  b
    ..writeln('});')
    ..writeln()
    ..writeln('Map<String, dynamic> toJson() => _\$${p.name}ToJson(this);')
    ..writeln('}');
  return b.toString();
}

void _field(StringBuffer b, ScaffoldField f) {
  b.writeln();
  _docComment(b, f.description, '');
  if (f.parent != null) {
    b
      ..writeln('@Field()')
      ..writeln('@Parent(${f.parent!.className})');
  } else {
    if (f.isId && f.dartName != 'id') b.writeln('@Id()');
    if (f.isVersion) b.writeln('@Version()');
    if (f.annotated) b.writeln(f.fieldAnnotation);
  }
  if (f.dartName != f.jsonName) {
    b.writeln('@JsonKey(name: ${dartString(f.jsonName)})');
  }
  b.writeln('final ${f.dartType} ${f.dartName};');
}

void _docComment(StringBuffer b, String? text, String indent) {
  if (text == null || text.trim().isEmpty) return;
  for (final line in text.trim().split(RegExp(r'\r?\n'))) {
    b.writeln('$indent/// ${line.trimRight()}'.trimRight());
  }
}
