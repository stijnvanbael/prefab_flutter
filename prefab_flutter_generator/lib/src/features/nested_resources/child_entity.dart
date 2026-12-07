import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

import '../../core/declarations.dart';
import '../../core/entity_reference.dart';
import '../../manifest/entity_manifest.dart';

/// An `@Entity` class that has a `@Parent` field: the facts the parent's
/// detail screen needs to link to the child's list (title, path, parent).
/// Read from the syntax tree of the declaring file, so a parent finds the
/// children that are declared in other files (which it does not import).
class ChildEntity {
  const ChildEntity({
    required this.className,
    required this.title,
    required this.path,
    required this.parent,
    required this.libraryUri,
    this.parentReference = const EntityReference(),
  });

  final String className;

  /// `@Entity.title`, or the class name in title case.
  final String title;

  /// `@Entity.path`, or the kebab-case plural of the class name.
  final String path;

  /// Class name of the parent named in `@Parent(...)`.
  final String parent;

  /// Library that declares the child.
  final String libraryUri;

  /// Where the parent class comes from (see [EntityReference]).
  final EntityReference parentReference;

  Map<String, Object?> toJson() => {
        'className': className,
        'title': title,
        'path': path,
        'parent': parent,
        'uri': libraryUri,
        'parentReference': parentReference.toJson(),
      };

  static ChildEntity fromJson(Map<String, dynamic> json) => ChildEntity(
        className: json['className'] as String,
        title: json['title'] as String,
        path: json['path'] as String,
        parent: json['parent'] as String,
        libraryUri: json['uri'] as String,
        parentReference: EntityReference.fromJson(
            json['parentReference'] as Map<String, dynamic>?),
      );
}

String _annotationName(Annotation a) {
  final name = a.name;
  return name is PrefixedIdentifier ? name.identifier.name : name.name;
}

/// The `@Entity` classes with a `@Parent` field in [source] (a file at [uri]).
List<ChildEntity> scanChildEntities(String source, String uri) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  final result = <ChildEntity>[];
  for (final declaration in unit.declarations) {
    if (declaration is! ClassDeclaration) continue;
    final className = declaration.name.lexeme;
    final entity = declaration.metadata
        .where((a) => _annotationName(a) == 'Entity' && a.constructorName == null)
        .firstOrNull;
    if (entity == null) continue;
    Annotation? parent;
    for (final member in declaration.members.whereType<FieldDeclaration>()) {
      parent ??= member.metadata
          .where((a) => _annotationName(a) == 'Parent' && a.constructorName == null)
          .firstOrNull;
    }
    if (parent == null) continue;
    final args = parent.arguments?.arguments ?? const <Expression>[];
    final positional = args.where((e) => e is! NamedExpression).toList();
    final target = positional.isEmpty ? null : positional.first;
    if (target is! Identifier) continue;
    final parentPrefix = target is PrefixedIdentifier ? target.prefix.name : null;
    final parentName =
        target is PrefixedIdentifier ? target.identifier.name : target.name;

    String? named(String name) {
      for (final e in entity.arguments?.arguments.whereType<NamedExpression>() ??
          const <NamedExpression>[]) {
        if (e.name.label.name != name) continue;
        final value = e.expression;
        if (value is StringLiteral && value.stringValue != null) {
          return value.stringValue;
        }
        return null;
      }
      return null;
    }

    result.add(ChildEntity(
      className: className,
      title: named('title') ?? EntityManifest.defaultTitle(className),
      path: named('path') ?? EntityManifest.pluralizeKebab(className),
      parent: parentName,
      libraryUri: uri,
      parentReference: EntityReference.of(unit, uri, prefix: parentPrefix),
    ));
  }
  return result;
}

/// Reads the child entities of the package.
class ChildEntitiesScanner extends DeclarationScanner<ChildEntity> {
  const ChildEntitiesScanner();

  static const instance = ChildEntitiesScanner();

  @override
  String get key => 'childEntities';

  @override
  String get marker => 'Parent';

  @override
  List<ChildEntity> scan(String source, String uri) =>
      scanChildEntities(source, uri);

  @override
  Map<String, Object?> toJson(ChildEntity c) => c.toJson();

  @override
  ChildEntity fromJson(Map<String, dynamic> json) => ChildEntity.fromJson(json);
}
