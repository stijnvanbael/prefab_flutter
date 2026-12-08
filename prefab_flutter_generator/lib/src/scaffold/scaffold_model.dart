import 'names.dart';

/// A Dart enum of the scaffolded models.
class ScaffoldEnum {
  ScaffoldEnum(this.name, List<String> jsonValues)
      : values = enumValueNames(jsonValues);

  final String name;

  /// Dart name and JSON value of each constant.
  final List<({String name, String json})> values;
}

/// What a file declares besides its main class: the enums and embedded classes
/// of one entity file or of `embedded.dart`.
mixin ScaffoldScope {
  /// Enums declared in this file.
  List<ScaffoldEnum> enums = [];

  /// Component enums this file uses, declared in `enums.dart`.
  Set<ScaffoldEnum> sharedEnums = {};

  /// Embedded classes (object properties) declared in this file.
  List<ScaffoldClass> classes = [];

  /// Component object schemas this file uses, declared in `embedded.dart`.
  Set<ScaffoldClass> sharedClasses = {};
}

/// A class for an object property (`address`): a JSON-serializable value class
/// without `@Entity`, kept in the entity file (an inline schema) or in
/// `embedded.dart` (a component schema, then [shared]).
class ScaffoldClass with ScaffoldScope {
  ScaffoldClass(this.name, {this.description, this.shared = false});

  String name;
  final String? description;
  final bool shared;
  final List<ScaffoldField> fields = [];
}

/// A field of an entity or of a parameters class.
class ScaffoldField {
  ScaffoldField({
    required this.jsonName,
    required this.dartName,
    required this.type,
    this.description,
    this.isRequired = false,
    this.isNullable = true,
  });

  /// The property name in the JSON document.
  final String jsonName;
  final String dartName;

  /// The Dart type without `?` (`String`, `List<String>`, `ProductStatus`).
  String type;
  String? description;

  /// Whether the constructor parameter is `required`.
  bool isRequired;

  /// Whether the Dart type is nullable.
  bool isNullable;

  /// The Dart enum when [type] is an enum.
  ScaffoldEnum? enumType;

  /// The embedded class when [type] is a class made from an object schema, or
  /// a `List` of one.
  ScaffoldClass? classType;

  /// `false` for types the generated UI cannot edit (objects, arrays): the
  /// field is kept in the class for JSON, without `@Field`.
  bool supported = true;

  /// `true` for a type the screens can show but not edit (an embedded object,
  /// a list of numbers): `@Field(on: {Place.detail})`, never in a form. The
  /// value is kept when the form saves.
  bool displayOnly = false;

  /// The field is in a parameters class: a form only, no places.
  bool inParameters = false;

  /// The type is an array (`List<...>`).
  bool get isList => type.startsWith('List<');

  /// Whether the type is a `List` of strings or of an enum: `tags` and
  /// `multiSelect` edit it.
  bool isEditableList = false;

  bool isId = false;
  bool isVersion = false;

  /// The entity of an `@Parent` field.
  ScaffoldEntity? parent;

  bool readOnly = false;
  bool filterable = false;
  bool sortable = false;

  /// `FormMode` names (`create`, `update`) when the field is in only one of
  /// the two request bodies.
  Set<String> formModes = {};

  /// `FieldWidget` value name, for example `multilineText`.
  String? widget;

  /// Source of each validator, for example `Validator.required`.
  List<String> validators = [];

  /// Whether the field is annotated with `@Field`.
  bool get annotated => !isId && !isVersion && supported;

  /// The `Place` names of `@Field(on:)`, in the order they are written; empty
  /// for every place.
  List<String> get places {
    if (inParameters) return const [];
    if (displayOnly || (isEditableList && readOnly)) return const ['detail'];
    if (isEditableList) return const ['detail', 'form'];
    return const [];
  }

  String get dartType => isNullable ? '$type?' : type;

  /// The `@Field(...)` annotation.
  String get fieldAnnotation {
    final args = <String>[
      if (places.isNotEmpty) 'on: {${places.map((p) => 'Place.$p').join(', ')}}',
      if (sortable) 'sortable: true',
      if (filterable) 'filterable: true',
      if (readOnly) 'readOnly: true',
      if (widget != null || validators.isNotEmpty || formModes.isNotEmpty)
        'form: FormOptions('
            '${[
          if (widget != null) 'widget: FieldWidget.$widget',
          if (validators.isNotEmpty) 'validators: [${validators.join(', ')}]',
          if (formModes.isNotEmpty)
            'on: {${formModes.map((m) => 'FormMode.$m').join(', ')}}',
        ].join(', ')})',
    ];
    return '@Field(${args.join(', ')})';
  }
}

/// The parameters of a named operation: a plain class with `@Field`s.
class ScaffoldParameters {
  ScaffoldParameters(this.name, this.fields);

  final String name;
  final List<ScaffoldField> fields;
}

/// A named operation (`POST /products/{id}/discount`): `@Update(path:)`.
class ScaffoldOperation {
  ScaffoldOperation(this.path, this.method, this.parameters);

  final String path;
  final String method;
  final ScaffoldParameters? parameters;
}

/// An entity derived from the paths of one resource.
class ScaffoldEntity with ScaffoldScope {
  ScaffoldEntity({
    required this.className,
    required this.collectionPath,
    required this.pathSegment,
    required this.idType,
  });

  final String className;

  /// The path template of the collection (`/products`).
  final String collectionPath;

  /// The last segment of [collectionPath]: `@Entity(path:)`.
  final String pathSegment;

  /// The Dart type of the id (`int` or `String`).
  final String idType;

  /// The name of the id path parameter (`id`, `productId`).
  String idParam = 'id';

  ScaffoldEntity? parent;

  /// The name of the path parameter of the parent (`postId`).
  String? parentParam;

  bool hasCreate = false;
  bool hasUpdate = false;
  bool hasDelete = false;
  bool streaming = false;

  /// `false` when the list is a plain array, `null` when it is unknown.
  bool? paged;

  String? description;
  List<ScaffoldField> fields = [];
  List<ScaffoldOperation> operations = [];

  /// The `@Entity(...)` annotation: only the parameters that differ from the
  /// defaults are written.
  String get entityAnnotation {
    final args = <String>[
      if (pathSegment != pluralizeKebab(className)) "path: ${dartString(pathSegment)}",
      if (paged == false) 'paged: false',
    ];
    return '@Entity(${args.join(', ')})';
  }

  String get fileName => '${snakeCase(className)}.dart';
}

/// What the command writes and what it found on the way.
class ScaffoldResult {
  ScaffoldResult(
    this.entities,
    this.sharedEnums,
    this.notes, {
    this.sharedClasses = const [],
  });

  final List<ScaffoldEntity> entities;
  final List<ScaffoldEnum> sharedEnums;

  /// The classes of the document's component object schemas that entities
  /// use, written to `embedded.dart`.
  final List<ScaffoldClass> sharedClasses;

  /// Things the developer should know: skipped paths, fields left out of the
  /// UI, assumptions.
  final List<String> notes;
}
