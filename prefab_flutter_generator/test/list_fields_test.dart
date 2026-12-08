import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:prefab_flutter_generator/builder.dart';
import 'package:test/test.dart';

import 'support/prefab_sources.dart';

// PF-79: List fields get chips in forms and chips in detail and list screens.

String _entity(String fields) => '''
import 'package:prefab_flutter/prefab_flutter.dart';

enum Channel { email, sms }

@Entity(title: 'Thing', path: 'things')
@Create()
@Update()
class Thing {
  final int? id;
  $fields
  factory Thing.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
''';

Future<String> _generate(String fields, String constructor) async {
  String? out;
  await testBuilder(
    prefabBuilder(BuilderOptions.empty),
    {
      ...prefabSources,
      'a|lib/thing.dart':
          _entity('$fields\n  Thing({this.id, $constructor});'),
    },
    outputs: {
      'a|lib/thing.prefab.dart': decodedMatches(predicate<String>((s) {
        out = s;
        return true;
      }, 'captured')),
    },
  );
  return out!;
}

Future<String> _buildError(String fields, String constructor) async {
  final logs = <String>[];
  try {
    await testBuilder(
      prefabBuilder(BuilderOptions.empty),
      {
        ...prefabSources,
        'a|lib/thing.dart':
            _entity('$fields\n  Thing({this.id, $constructor});'),
      },
      onLog: (r) => logs.add('${r.message} ${r.error ?? ''}'),
    );
  } catch (e) {
    logs.add(e.toString());
  }
  return logs.join('\n');
}

void main() {
  group('PF-79 list fields', () {
    test('List<String> is a PrefabTagsField by default', () async {
      final out = await _generate(
        '@Field() final List<String>? tags;',
        'this.tags',
      );
      expect(out, contains('PrefabTagsField('));
      expect(out, contains('initialValue: _tagsValue'));
      expect(out, contains('_tagsValue = List.of(item.tags ?? const [])'));
      expect(out, contains('tags: _tagsValue.isEmpty ? null : _tagsValue'));
    });

    test('a List of an enum is a PrefabMultiSelectField', () async {
      final out = await _generate(
        '@Field() final List<Channel> channels;',
        'required this.channels',
      );
      expect(out, contains('PrefabMultiSelectField<Channel>('));
      expect(out, contains('options: Channel.values'));
      expect(out, contains('channels: _channelsValue,'));
      expect(out, contains('_channelsValue = List.of(item.channels)'));
    });

    test('the detail screen and the list tile show chips', () async {
      final out = await _generate(
        '@Field() final String name;\n'
        '@Field() final List<Channel>? channels;\n'
        '@Field() final List<String>? tags;',
        'required this.name, this.channels, this.tags',
      );
      expect(out, contains('PrefabChipList(values: thing.tags)'));
      expect(
        out,
        contains('PrefabChipList(values: thing.channels?.map((e) => e.name))'),
      );
    });

    test('Validator.required needs at least one value', () async {
      final out = await _generate(
        '@Field(form: FormOptions(validators: [Validator.required]))'
        ' final List<String> tags;',
        'required this.tags',
      );
      expect(out, contains('value == null || value.isEmpty'));
    });

    test('a non-nullable list without Validator.required may be empty',
        () async {
      final out = await _generate(
        '@Field() final List<String> tags;',
        'required this.tags',
      );
      expect(out, isNot(contains('validator:')));
    });

    test('FieldWidget.tags on another type fails with the field name',
        () async {
      final log = await _buildError(
        '@Field(form: FormOptions(widget: FieldWidget.tags))'
        ' final List<int> tags;',
        'required this.tags',
      );
      expect(log, contains('"tags"'));
      expect(log, contains('List<String>'));
    });

    test('FieldWidget.multiSelect on a List<String> fails', () async {
      final log = await _buildError(
        '@Field(form: FormOptions(widget: FieldWidget.multiSelect))'
        ' final List<String> tags;',
        'required this.tags',
      );
      expect(log, contains('"tags"'));
      expect(log, contains('List of an enum'));
    });

    test('text validators on a list fail with the field name', () async {
      final log = await _buildError(
        '@Field(form: FormOptions(validators: [Validator.email]))'
        ' final List<String> tags;',
        'required this.tags',
      );
      expect(log, contains('tags'));
      expect(log, contains('Only Validator.required'));
    });

    test('a list kept out of the form is carried over by the edit screen',
        () async {
      final out = await _generate(
        '@Field(on: {Place.detail}) final List<int>? weights;',
        'this.weights',
      );
      expect(out, contains('weights: _item!.weights'));
      expect(out, contains('PrefabChipList(values: thing.weights?.map('));
      expect(out, isNot(contains('PrefabTagsField')));
    });
  });
}
