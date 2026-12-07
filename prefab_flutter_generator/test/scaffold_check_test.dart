import 'dart:convert';
import 'dart:io';

import 'package:prefab_flutter_generator/src/scaffold/check.dart';
import 'package:prefab_flutter_generator/src/scaffold/command.dart';
import 'package:prefab_flutter_generator/src/scaffold/scaffold.dart';
import 'package:test/test.dart';

Map<String, Object?> _ref(String name) => {r'$ref': '#/components/schemas/$name'};

Map<String, Object?> _json(Object schema, [String code = '200']) => {
      code: {
        'description': 'OK',
        'content': {
          'application/json': {'schema': schema},
        },
      },
    };

Map<String, Object?> _body(Object schema) => {
      'content': {
        'application/json': {'schema': schema},
      },
    };

Map<String, Object?> _idParam(String name) => {
      'name': name,
      'in': 'path',
      'required': true,
      'schema': {'type': 'integer', 'format': 'int64'},
    };

/// A document with `/products` (create, update, delete, a `discount`
/// operation) and the nested `/products/{productId}/reviews`.
Map<String, Object?> _document({
  Map<String, Object?> product = const {},
  List<String> productRequired = const ['name'],
  bool delete = true,
  bool discount = true,
  Map<String, Object?> discountBody = const {
    'percent': {'type': 'integer'},
  },
  bool reviews = true,
}) =>
    {
      'openapi': '3.0.1',
      'paths': {
        '/products': {
          'get': {
            'responses': _json({
              'type': 'object',
              'properties': {
                'content': {'type': 'array', 'items': _ref('Product')},
              },
            }),
          },
          'post': {
            'requestBody': _body(_ref('Product')),
            'responses': _json(_ref('Product'), '201'),
          },
        },
        '/products/{id}': {
          'parameters': [_idParam('id')],
          'get': {'responses': _json(_ref('Product'))},
          'put': {
            'requestBody': _body(_ref('Product')),
            'responses': _json(_ref('Product')),
          },
          if (delete)
            'delete': {
              'responses': {'204': {'description': 'No content'}},
            },
        },
        if (discount)
          '/products/{id}/discount': {
            'parameters': [_idParam('id')],
            'post': {
              'requestBody': _body({
                'type': 'object',
                'required': ['percent'],
                'properties': discountBody,
              }),
              'responses': {'204': {'description': 'No content'}},
            },
          },
        if (reviews) ...{
          '/products/{productId}/reviews': {
            'parameters': [_idParam('productId')],
            'get': {
              'responses': _json({
                'type': 'array',
                'items': _ref('Review'),
              }),
            },
            'post': {
              'requestBody': _body(_ref('Review')),
              'responses': _json(_ref('Review'), '201'),
            },
          },
          '/products/{productId}/reviews/{id}': {
            'parameters': [_idParam('productId'), _idParam('id')],
            'get': {'responses': _json(_ref('Review'))},
          },
        },
      },
      'components': {
        'schemas': {
          'Product': {
            'type': 'object',
            'required': productRequired,
            'properties': {
              'id': {'type': 'integer', 'format': 'int64'},
              'name': {'type': 'string'},
              'price': {'type': 'number'},
              'status': {
                'type': 'string',
                'enum': ['ACTIVE', 'RETIRED'],
              },
              ...product,
            },
          },
          'Review': {
            'type': 'object',
            'properties': {
              'id': {'type': 'integer', 'format': 'int64'},
              'stars': {'type': 'integer'},
            },
          },
        },
      },
    };

ScaffoldResult _derive(Map<String, Object?> doc, {Set<String> only = const {}}) =>
    scaffoldModels(jsonEncode(doc), only: only).result;

/// The models the command writes for [doc], as a [checkDrift] input.
ModelSources _models(Map<String, Object?> doc) => {
      for (final f in scaffoldModels(jsonEncode(doc)).files) f.name: f.content,
    };

List<String> _differences(
  Map<String, Object?> doc,
  ModelSources models, {
  Set<String> only = const {},
}) =>
    [
      for (final e in checkDrift(
        _derive(doc, only: only),
        models,
        complete: only.isEmpty,
      ).differences.entries)
        for (final d in e.value) '${e.key}: $d',
    ];

void main() {
  group('PF-76 drift between models and document', () {
    test('freshly scaffolded models do not differ', () {
      final doc = _document();
      final report = checkDrift(_derive(doc), _models(doc));
      expect(report.hasDrift, isFalse);
      expect(report.format(), 'The models match the document.');
    });

    test('edits that are yours are not drift: labels, widgets, validators, '
        'a renamed field with @JsonKey, a hand-written enum', () {
      final doc = _document();
      final models = _models(doc);
      final product = models['product.dart']!
          .replaceAll('@Field()\n  final String name;',
              "@Field(label: 'Title', form: FormOptions(validators: [Validator.required]))\n  final String name;")
          .replaceAll('final double? price;',
              "@JsonKey(name: 'price')\n  final double? cost;");
      expect(_differences(doc, {...models, 'product.dart': product}), isEmpty);
    });

    test('a property that is only in the document', () {
      final doc = _document(product: {'sku': {'type': 'string'}});
      final models = _models(_document());
      expect(_differences(doc, models),
          ['Product: property sku (String?) is in the document, but not in the model']);
    });

    test('a field that is only in the model', () {
      final models = _models(_document(product: {'sku': {'type': 'string'}}));
      expect(_differences(_document(), models), [
        'Product: field sku (String?) is in the model, but not in the document',
      ]);
    });

    test('a field with another type, or nullability', () {
      final models = _models(_document());
      final changed = _document(
        product: {'price': {'type': 'string'}},
        productRequired: ['name', 'status'],
      );
      expect(_differences(changed, models), [
        'Product: price: the document says String, the model says double',
        'Product: status: required and not nullable in the document, but '
            'nullable in the model',
      ]);
      expect(
        _differences(_document(), _models(changed)),
        [
          'Product: price: the document says double, the model says String',
          'Product: status: nullable in the document, but not in the model',
        ],
      );
    });

    test('your own class for an object, your own enum for an enum are fine',
        () {
      final doc = _document(product: {
        'address': {'type': 'object'},
        'tags': {'type': 'array', 'items': _ref('Review')},
      });
      final product = _models(doc)['product.dart']!
          .replaceAll('Map<String, dynamic>? address', 'Address? address')
          .replaceAll('ProductStatus? status', 'Status? status');
      expect(
          _differences(doc, {..._models(doc), 'product.dart': product}), isEmpty);
    });

    test('a field in json_serializable naming is matched by its JSON name', () {
      final doc = _document(product: {'created_at': {'type': 'string', 'format': 'date-time'}});
      final models = _models(doc);
      expect(models['product.dart'], contains("@JsonKey(name: 'created_at')"));
      final snake = models['product.dart']!
          .replaceAll("@JsonKey(name: 'created_at')\n", '')
          .replaceAll('@JsonSerializable()', '@JsonSerializable(fieldRename: FieldRename.snake)');
      expect(_differences(doc, {...models, 'product.dart': snake}), isEmpty);
    });

    test('annotations: create, update, delete and operations', () {
      final models = _models(_document());
      final doc = _document(delete: false, discount: false);
      expect(_differences(doc, models), [
        'Product: the model has @Delete, but the document has no delete '
            '(DELETE on the item path)',
        'Product: the model has @Update(path: \'discount\'), but the document '
            'has no such operation',
      ]);
      expect(_differences(_document(), _models(doc)), [
        'Product: the document has delete (DELETE on the item path), but the '
            'model has no @Delete',
        'Product: operation POST /products/{id}/discount is in the document, '
            "but the model has no @Update(path: 'discount')",
      ]);
    });

    test('the parameters of a named operation', () {
      final models = _models(_document());
      final doc = _document(discountBody: {
        'percent': {'type': 'integer'},
        'reason': {'type': 'string'},
      });
      expect(_differences(doc, models), [
        'Product: operation discount, parameters ProductDiscountParameters: '
            'property reason (String?) is in the document, but not in the model',
      ]);
      final noBody = _document(discountBody: const {});
      expect(_differences(noBody, models), [
        'Product: operation discount has no request body in the document, but '
            'the model has parameters: ProductDiscountParameters',
        ]);
      expect(_differences(_document(), _models(noBody)), [
        'Product: operation discount has a request body in the document, but '
            'the model has no parameters class',
      ]);
    });

    test('entities on one side only, and parents', () {
      final models = _models(_document());
      expect(_differences(_document(reviews: false), models), [
        'Review: is a model (review.dart) but is not in the document',
      ]);
      final noReviews = _models(_document(reviews: false));
      expect(_differences(_document(), noReviews), [
        'Review: is in the document (/products/{productId}/reviews) but has no model',
      ]);
      final noParent = {
        ...models,
        'review.dart': models['review.dart']!.replaceAll('@Parent(Product)', ''),
      };
      expect(_differences(_document(), noParent), [
        'Review: is nested under /products, but the model has no @Parent',
      ]);
    });

    test('a renamed class is matched by its path; paged and path are compared',
        () {
      final models = _models(_document());
      final renamed = {
        ...models,
        'product.dart': models['product.dart']!
            .replaceAll('Product', 'Article')
            .replaceAll('@Entity()', '@Entity(path: \'products\')'),
        'review.dart':
            models['review.dart']!.replaceAll('@Parent(Product)', '@Parent(Article)'),
      };
      expect(_differences(_document(), renamed), isEmpty);
      final unpaged = {
        ...models,
        'review.dart':
            models['review.dart']!.replaceAll('@Entity(paged: false)', '@Entity()'),
      };
      expect(_differences(_document(), unpaged), [
        'Review: the list answers a plain array, but the model is paged',
      ]);
    });

    test('--only limits the check and ignores the other models', () {
      final models = _models(_document());
      final doc = _document(reviews: false);
      expect(_differences(doc, models, only: {'products'}), isEmpty);
      expect(_differences(doc, models), [
        'Review: is a model (review.dart) but is not in the document',
      ]);
      // The parents of the named entity are checked too.
      final drifted = _document(product: {'sku': {'type': 'string'}});
      expect(_differences(drifted, models, only: {'reviews'}), [
        'Product: property sku (String?) is in the document, but not in the model',
      ]);
    });

    test('generated files are not read as models', () {
      final dir = Directory.systemTemp.createTempSync('scaffold_check');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/a.dart').writeAsStringSync('class A {}');
      File('${dir.path}/a.g.dart').writeAsStringSync('class B {}');
      File('${dir.path}/a.prefab.dart').writeAsStringSync('class C {}');
      Directory('${dir.path}/sub').createSync();
      File('${dir.path}/sub/d.dart').writeAsStringSync('class D {}');
      expect(readModelSources(dir.path).keys, ['a.dart', 'sub/d.dart']);
      expect(() => readModelSources('${dir.path}/missing'),
          throwsA(isA<ScaffoldException>()));
    });
  });

  group('PF-76 command --check', () {
    late Directory dir;
    late File document;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('scaffold_check_cmd');
      document = File('${dir.path}/openapi.json')
        ..writeAsStringSync(jsonEncode(_document()));
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<(int, String, String)> run(List<String> args) async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await runScaffoldCommand(args, output: out, errors: err);
      return (code, out.toString(), err.toString());
    }

    test('exits 0 when the models match, 1 when they differ, and writes nothing',
        () async {
      final models = '${dir.path}/models';
      await run([document.path, '--out', models]);
      final before = readModelSources(models);

      var (code, out, _) = await run([document.path, '--out', models, '--check']);
      expect(code, 0);
      expect(out, contains('The models match the document.'));

      document.writeAsStringSync(
          jsonEncode(_document(product: {'sku': {'type': 'string'}})));
      (code, out, _) = await run([document.path, '--out', models, '--check']);
      expect(code, 1);
      expect(out, contains('Product\n  - property sku (String?) is in the document'));
      expect(out, contains('1 difference between the models and the document.'));
      expect(readModelSources(models), before);
    });

    test('--check cannot be combined with --force or --dry-run, and needs the '
        'folder', () async {
      expect((await run([document.path, '--check', '--force'])).$1, 64);
      expect((await run([document.path, '--check', '--dry-run'])).$1, 64);
      final (code, _, err) =
          await run([document.path, '--out', '${dir.path}/none', '--check']);
      expect(code, 1);
      expect(err, contains('Folder not found'));
    });
  });
}
