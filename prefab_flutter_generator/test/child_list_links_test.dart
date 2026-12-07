import 'dart:convert';

import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:prefab_flutter_generator/builder.dart';
import 'package:prefab_flutter_generator/src/features/nested_resources/child_entity.dart';
import 'package:test/test.dart';

import 'support/prefab_sources.dart';

String _entity(String name, String path, {String? parent}) => '''
@Entity(title: '$name', path: '$path')
class $name {
  final int id;
  ${parent == null ? '' : '@Parent($parent) @Field(on: {}) final int ${parent[0].toLowerCase()}${parent.substring(1)}Id;'}
  @Field()
  final String label;
  $name({required this.id, ${parent == null ? '' : 'required this.${parent[0].toLowerCase()}${parent.substring(1)}Id, '}required this.label});
  factory $name.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
''';

const _header = "import 'package:prefab_flutter/prefab_flutter.dart';\n";

Future<String> _generate(
  Map<String, String> files,
  String target, {
  List<String>? log,
  Map<String, Object?> extraDeclarations = const {},
}) async {
  String? out;
  await testBuilder(
    prefabBuilder(BuilderOptions.empty),
    {
      ...prefabSources,
      for (final e in files.entries) 'a|lib/${e.key}': e.value,
      for (final e in files.entries)
        'a|lib/${e.key.replaceFirst('.dart', '.prefab_declarations.json')}':
            jsonEncode({
          ...extraDeclarations,
          'childEntities': [
            for (final c
                in scanChildEntities(e.value, 'package:a/${e.key}'))
              c.toJson(),
          ],
        }),
    },
    onLog: log == null ? null : (r) => log.add(r.message),
    outputs: {
      for (final file in files.keys.where((k) => k.endsWith('.dart')))
        'a|lib/${file.replaceFirst('.dart', '.prefab.dart')}':
            decodedMatches(predicate<String>((s) {
          if (file == target) out = s;
          return true;
        }, 'captured')),
    },
  );
  return out!;
}

String _detail(String generated, String entity) {
  final start = generated.indexOf('class ${entity}DetailScreen');
  final end = generated.indexOf(RegExp(r'\nclass '), start + 1);
  return generated.substring(start, end == -1 ? generated.length : end);
}

void main() {
  group('scanChildEntities', () {
    test('PF-35 reads title, path and parent, with defaults', () {
      final children = scanChildEntities('''
import 'package:prefab_flutter/prefab_flutter.dart' as p;
@p.Entity(title: 'Rev', path: 'rev')
class Review { @p.Parent(Product) final int productId; }
@Entity()
class ProductOrder { @Parent(p.Order) final int orderId; }
@Entity()
class Plain { final int id; }
''', 'package:a/x.dart');
      expect(children.map((c) => (c.className, c.title, c.path, c.parent)), [
        ('Review', 'Rev', 'rev', 'Product'),
        ('ProductOrder', 'Product Order', 'product-orders', 'Order'),
      ]);
    });
  });

  group('links from the detail screen to child lists', () {
    test('PF-35 an entity without children has no link', () async {
      final out = await _generate(
          {'shop.dart': _header + _entity('Product', 'products')},
          'shop.dart');
      expect(_detail(out, 'Product'), isNot(contains('ListTile(')));
    });

    test('PF-35 one child in the same file', () async {
      final out = await _generate({
        'shop.dart': _header +
            _entity('Product', 'products') +
            _entity('Review', 'reviews', parent: 'Product'),
      }, 'shop.dart');
      final detail = _detail(out, 'Product');
      expect(detail, contains("title: const Text('Review')"));
      expect(detail, contains(r"context.push('/products/$id/reviews')"));
      expect(_detail(out, 'Review'), isNot(contains('ListTile(')));
    });

    test('PF-35 several children, every nesting depth', () async {
      final out = await _generate({
        'shop.dart': _header +
            _entity('Order', 'orders') +
            _entity('OrderLine', 'lines', parent: 'Order') +
            _entity('Shipment', 'shipments', parent: 'Order') +
            _entity('Note', 'notes', parent: 'OrderLine'),
      }, 'shop.dart');
      final order = _detail(out, 'Order');
      expect(order, contains(r"context.push('/orders/$id/lines')"));
      expect(order, contains(r"context.push('/orders/$id/shipments')"));
      expect(order, isNot(contains('/notes')));
      expect(
          _detail(out, 'OrderLine'),
          contains(
              r"context.push('/orders/$orderId/lines/$id/notes')"));
      expect(_detail(out, 'Note'), isNot(contains('ListTile(')));
    });

    test('PF-35 children declared in another file', () async {
      final files = {
        'shop.dart': _header + _entity('Product', 'products'),
        'review.dart': "$_header import 'shop.dart';\n"
            "${_entity('Review', 'reviews', parent: 'Product')}",
        'reply.dart': "$_header import 'review.dart';\n"
            "${_entity('Reply', 'replies', parent: 'Review')}",
      };
      final product = await _generate(files, 'shop.dart');
      expect(_detail(product, 'Product'),
          contains(r"context.push('/products/$id/reviews')"));
      final review = await _generate(files, 'review.dart');
      expect(_detail(review, 'Review'),
          contains(r"context.push('/products/$productId/reviews/$id/replies')"));
    });

    test('PF-35 a promoted detail screen gets a warning', () async {
      final log = <String>[];
      final out = await _generate({
        'shop.dart': '$_header${_entity('Product', 'products')}'
            "${_entity('Review', 'reviews', parent: 'Product')}"
            '@Promoted()\nclass ProductDetailScreen {}\n',
      }, 'shop.dart', log: log, extraDeclarations: {
        'promoted': [
          {'name': 'ProductDetailScreen', 'uri': 'package:a/shop.dart'}
        ],
      });
      expect(out, isNot(contains('class ProductDetailScreen')));
      expect(log.join('\n'),
          contains('ProductDetailScreen is @Promoted, so it does not link'));
    });
  });
}
