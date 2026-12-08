import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:prefab_flutter_generator/builder.dart';
import 'package:prefab_flutter_generator/src/manifest/entity_manifest.dart';
import 'package:test/test.dart';

import 'support/prefab_sources.dart';

Future<String> _generate(String source) async {
  String? out;
  await testBuilder(
    prefabBuilder(BuilderOptions.empty),
    {...prefabSources, 'a|lib/a.dart': source},
    outputs: {
      'a|lib/a.prefab.dart': decodedMatches(predicate<String>((s) {
        out = s;
        return true;
      }, 'captured')),
    },
  );
  return out!;
}

String _entity(String annotation, String name, {String? parent}) => '''
$annotation
class $name {
  final int id;
  ${parent == null ? '' : '@Parent($parent) @Field(on: {}) final int parentId;'}
  @Field()
  final String label;
  $name({required this.id, ${parent == null ? '' : 'required this.parentId, '}required this.label});
  factory $name.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
''';

const _header = "import 'package:prefab_flutter/prefab_flutter.dart';\n";

/// The `AppBar` title of the screen class [screen] in [code].
String? _appBarTitle(String code, String screen) {
  final start = code.indexOf('class $screen ');
  if (start < 0) return null;
  return RegExp(r"appBar: AppBar\(\s*title: const Text\('((?:[^'\\]|\\.)*)'\)")
      .firstMatch(code.substring(start))?[1];
}

void main() {
  group('pluralizeTitle', () {
    String p(String t) => EntityManifest.pluralizeTitle(t);

    test('appends s', () {
      expect(p('Product'), 'Products');
      expect(p('Report'), 'Reports');
      expect(p('Review'), 'Reviews');
    });

    test('consonant + y becomes ies, vowel + y appends s', () {
      expect(p('Category'), 'Categories');
      expect(p('Day'), 'Days');
    });

    test('s, x, z, ch and sh get es', () {
      expect(p('Address'), 'Addresses');
      expect(p('Box'), 'Boxes');
      expect(p('Waltz'), 'Waltzes');
      expect(p('Batch'), 'Batches');
      expect(p('Dish'), 'Dishes');
    });

    test('only the last word changes and the case is kept', () {
      expect(p('Product Order'), 'Product Orders');
      expect(p('Study Category'), 'Study Categories');
      expect(p('HTTP Request'), 'HTTP Requests');
    });
  });

  group('list screen title', () {
    test('is the plural of the inferred title', () async {
      final code = await _generate(
          _header + _entity('@Entity()', 'ProductCategory'));
      expect(_appBarTitle(code, 'ProductCategoryListScreen'),
          'Product Categories');
      expect(_appBarTitle(code, 'ProductCategoryDetailScreen'),
          'Product Category');
    });

    test('is the plural of an explicit title', () async {
      final code = await _generate(
          _header + _entity("@Entity(title: 'Review')", 'Product'));
      expect(_appBarTitle(code, 'ProductListScreen'), 'Reviews');
      expect(_appBarTitle(code, 'ProductDetailScreen'), 'Review');
    });

    test('pluralTitle overrides the inferred plural', () async {
      final code = await _generate([
        _header,
        _entity("@Entity(title: 'Person', pluralTitle: 'People')", 'Person'),
        _entity("@Entity(title: 'Child', pluralTitle: 'Children')", 'Kid',
            parent: 'Person'),
      ].join());
      expect(_appBarTitle(code, 'PersonListScreen'), 'People');
      expect(_appBarTitle(code, 'PersonDetailScreen'), 'Person');
      expect(_appBarTitle(code, 'KidListScreen'), 'Children');
      expect(_appBarTitle(code, 'KidDetailScreen'), 'Child');
    });

    test('forms keep the singular title', () async {
      final code = await _generate([
        _header,
        _entity("@Entity(title: 'Person', pluralTitle: 'People')\n"
            '@Create()\n@Update()', 'Person'),
      ].join());
      expect(_appBarTitle(code, 'PersonCreateScreen'), 'Person');
      expect(_appBarTitle(code, 'PersonEditScreen'), 'Person');
    });
  });

  group('breadcrumbs', () {
    const source = '$_header'
        "@Entity(title: 'Person', pluralTitle: 'People')\n"
            'class Person {\n'
            '  final int id;\n'
            '  @Field()\n'
            '  final String name;\n'
            '  Person({required this.id, required this.name});\n'
            '  factory Person.fromJson(Map<String, dynamic> json) => throw 0;\n'
            '  Map<String, dynamic> toJson() => {};\n'
            '}\n'
            "@Entity(title: 'Task')\n"
            'class Task {\n'
            '  final int id;\n'
            '  @Parent(Person) @Field(on: {}) final int personId;\n'
            '  @Field()\n'
            '  final String title;\n'
            '  Task({required this.id, required this.personId, required this.title});\n'
            '  factory Task.fromJson(Map<String, dynamic> json) => throw 0;\n'
            '  Map<String, dynamic> toJson() => {};\n'
            '}\n'
            "@Entity(title: 'Note')\n"
            'class Note {\n'
            '  final int id;\n'
            '  @Parent(Task) @Field(on: {}) final int taskId;\n'
            '  @Field()\n'
            '  final String text;\n'
            '  Note({required this.id, required this.taskId, required this.text});\n'
            '  factory Note.fromJson(Map<String, dynamic> json) => throw 0;\n'
            '  Map<String, dynamic> toJson() => {};\n'
            '}\n';

    test('end in the plural title on the list screen, the singular on the '
        'detail screen', () async {
      final code = await _generate(source);
      String lastCrumb(String screen) {
        final start = code.indexOf('class $screen ');
        final end = code.indexOf('\nclass ', start + 1);
        final body = code.substring(start, end < 0 ? code.length : end);
        return RegExp(r"const PrefabBreadcrumb\(label: '([^']*)'\)")
            .firstMatch(body)![1]!;
      }

      expect(lastCrumb('NoteListScreen'), 'Notes');
      expect(lastCrumb('NoteDetailScreen'), 'Note');
    });
  });
}
