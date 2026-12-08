import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:logging/logging.dart';
import 'package:prefab_flutter_generator/builder.dart';
import 'package:test/test.dart';

import 'support/prefab_sources.dart';

String _entity(String name, String annotations, {String extra = ''}) => '''
@Entity(title: '$name', path: '${name.toLowerCase()}s')
$annotations
class $name {
  final int? id;
  @Field()
  final String name;
  $extra
  $name({this.id, required this.name});
  factory $name.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
''';

Future<String> _generate(String body, {String file = 'shop'}) async {
  String? out;
  await testBuilder(
    prefabBuilder(BuilderOptions.empty),
    {
      ...prefabSources,
      'a|lib/$file.dart':
          "import 'package:prefab_flutter/prefab_flutter.dart';\n$body",
    },
    outputs: {
      'a|lib/$file.prefab.dart': decodedMatches(predicate<String>((s) {
        out = s;
        return true;
      })),
    },
  );
  return out!;
}

void main() {
  group('PF-83 navigation destinations', () {
    test('AC#1 every top-level entity is a destination, nested ones are not',
        () async {
      final out = await _generate('''
${_entity('Product', '')}
${_entity('Review', '', extra: '@Parent(Product) @Field(on: {}) final int productId = 0;')}
${_entity('Order', '')}
''');
      expect(out, contains('List<PrefabDestination> get \$shopDestinations'));
      expect(out, contains("label: 'Product'"));
      expect(out, contains("path: '/products'"));
      expect(out, contains("label: 'Order'"));
      expect(out, contains("path: '/orders'"));
      expect(out, isNot(contains("path: '/reviews'")));
    });

    test('AC#3 defaults need no configuration', () async {
      final out = await _generate(_entity('Product', ''));
      expect(out, contains('icon: Icons.folder_outlined'));
      expect(out, isNot(contains('order:')));
    });

    test('AC#3 icon, label and order come from @Destination', () async {
      final out = await _generate(_entity('Product',
          "@Destination(icon: 'inventory_2', label: 'Catalogue', order: 2)"));
      expect(out, contains('icon: Icons.inventory_2'));
      expect(out, contains("label: 'Catalogue'"));
      expect(out, contains('order: 2'));
    });

    test('AC#3 enabled: false leaves the entity out', () async {
      final out = await _generate('''
${_entity('Product', '')}
${_entity('Audit', '@Destination(enabled: false)')}
''');
      final destinations = out.substring(out.indexOf('get \$shopDestinations'));
      expect(destinations, contains("path: '/products'"));
      expect(destinations, isNot(contains("path: '/audits'")));
      // The entity keeps its routes.
      expect(out, contains("path: '/audits'"));
    });

    test('AC#3 without any destination no getter is generated', () async {
      final out = await _generate(_entity('Audit', '@Destination(enabled: false)'));
      expect(out, isNot(contains('Destinations')));
    });

    test('the getter is named after the source file', () async {
      final out =
          await _generate(_entity('Product', ''), file: 'user_account');
      expect(out, contains('\$userAccountDestinations'));
    });

    test('a quote in a label is escaped', () async {
      final out = await _generate(
          _entity('Product', r"@Destination(label: 'Bob\'s shop')"));
      expect(out, contains(r"label: 'Bob\'s shop'"));
    });

    test('AC#3 an icon that is not a member name fails the build', () async {
      final severe = <String>[];
      await testBuilder(
        prefabBuilder(BuilderOptions.empty),
        {
          ...prefabSources,
          'a|lib/shop.dart': "import 'package:prefab_flutter/prefab_flutter.dart';\n"
              "${_entity('Product', "@Destination(icon: 'Not An Icon')")}",
        },
        onLog: (r) {
          if (r.level >= Level.SEVERE) severe.add(r.message);
        },
        outputs: {},
      );
      expect(severe.join('\n'), contains('must be the name of a member of Icons'));
    });
  });
}
