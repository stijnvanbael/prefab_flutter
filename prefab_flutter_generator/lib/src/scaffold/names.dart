/// The words of an identifier or JSON name: `created_at`, `createdAt`,
/// `CreatedAt`, `CREATED-AT` and `created at` are `created`, `at`.
List<String> words(String name) => RegExp(r'[A-Z]+(?![a-z])|[A-Z]?[a-z]+|\d+')
    .allMatches(name)
    .map((m) => m[0]!.toLowerCase())
    .toList();

String _cap(String w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1);

String pascalCase(String name) => words(name).map(_cap).join();

String snakeCase(String name) => words(name).join('_');

/// A Dart identifier for a property name. Names that are already camelCase
/// stay as they are; `created_at` becomes `createdAt`. A reserved word gets a
/// `Value` suffix.
String camelCase(String name) {
  var result = RegExp(r'^[a-z][A-Za-z0-9]*$').hasMatch(name)
      ? name
      : () {
          final w = words(name);
          if (w.isEmpty) return 'value';
          return w.first + w.skip(1).map(_cap).join();
        }();
  if (RegExp(r'^[0-9]').hasMatch(result)) result = 'value$result';
  return _reserved.contains(result) ? '${result}Value' : result;
}

/// The class name of a schema name or path segment (`product_order` ->
/// `ProductOrder`).
String className(String name) {
  final result = pascalCase(name);
  if (result.isEmpty) return 'Entity';
  return RegExp(r'^[0-9]').hasMatch(result) ? 'Entity$result' : result;
}

/// The singular of a path segment (`categories` -> `category`, `boxes` ->
/// `box`, `products` -> `product`), for entities whose schema has no name.
String singular(String word) {
  if (word.endsWith('ies') && word.length > 3) {
    return '${word.substring(0, word.length - 3)}y';
  }
  if (RegExp(r'(s|x|z|ch|sh)es$').hasMatch(word)) {
    return word.substring(0, word.length - 2);
  }
  if (word.endsWith('s') && !word.endsWith('ss') && word.length > 1) {
    return word.substring(0, word.length - 1);
  }
  return word;
}

/// The default `@Entity.path` of a class: its kebab-case plural. The same rule
/// as `EntityManifest.pluralizeKebab`, repeated here so that the command does
/// not load the analyzer (a test keeps the two equal).
String pluralizeKebab(String className) {
  final w = words(className);
  if (w.isEmpty) return className.toLowerCase();
  final last = w.removeLast();
  final String plural;
  if (RegExp(r'[^aeiou]y$').hasMatch(last)) {
    plural = '${last.substring(0, last.length - 1)}ies';
  } else if (RegExp(r'(s|x|z|ch|sh)$').hasMatch(last)) {
    plural = '${last}es';
  } else {
    plural = '${last}s';
  }
  return [...w, plural].join('-');
}

/// A Dart string literal: raw when that is possible and keeps the text
/// readable (regular expressions), escaped otherwise.
String dartString(String value, {bool preferRaw = false}) {
  if (preferRaw && !value.contains("'") && !RegExp(r'[\r\n]').hasMatch(value)) {
    return "r'$value'";
  }
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t');
  return "'$escaped'";
}

/// Dart names for the JSON values of an enum, unique within the enum:
/// `ON_HOLD` -> `onHold`, `in-stock` -> `inStock`, `1st` -> `value1st`.
List<({String name, String json})> enumValueNames(List<String> jsonValues) {
  final used = <String>{};
  final result = <({String name, String json})>[];
  for (final json in jsonValues) {
    var name = camelCase(json);
    // `values`, `index` and `name` clash with members of every enum.
    if (const {'values', 'index', 'name', 'hashCode', 'toString'}.contains(name)) {
      name = '${name}Value';
    }
    final base = name;
    for (var i = 2; !used.add(name); i++) {
      name = '$base$i';
    }
    result.add((name: name, json: json));
  }
  return result;
}

const _reserved = {
  'abstract', 'as', 'assert', 'async', 'await', 'break', 'case', 'catch',
  'class', 'const', 'continue', 'covariant', 'default', 'deferred', 'do',
  'dynamic', 'else', 'enum', 'export', 'extends', 'extension', 'external',
  'factory', 'false', 'final', 'finally', 'for', 'get', 'hide', 'if',
  'implements', 'import', 'in', 'interface', 'is', 'late', 'library', 'mixin',
  'new', 'null', 'on', 'operator', 'part', 'required', 'rethrow', 'return',
  'set', 'show', 'static', 'super', 'switch', 'sync', 'this', 'throw', 'true',
  'try', 'typedef', 'var', 'void', 'while', 'with', 'yield',
};
