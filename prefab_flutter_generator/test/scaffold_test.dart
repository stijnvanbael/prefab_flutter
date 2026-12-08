import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:prefab_flutter_generator/src/manifest/entity_manifest.dart';
import 'package:prefab_flutter_generator/src/scaffold/command.dart';
import 'package:prefab_flutter_generator/src/scaffold/names.dart';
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

/// A document in the style SpringDoc writes for Prefab.
Map<String, Object?> _document({
  Map<String, Object?> paths = const {},
  Map<String, Object?> schemas = const {},
}) =>
    {
      'openapi': '3.0.1',
      'paths': paths,
      'components': {'schemas': schemas},
    };

/// `/products` with list, create, get, update and delete.
Map<String, Object?> _productDocument({
  Map<String, Object?> product = const {},
  Map<String, Object?> createRequest = const {},
  Map<String, Object?> updateRequest = const {},
  List<Object?> listParameters = const [],
  Map<String, Object?> extraPaths = const {},
  Map<String, Object?> extraSchemas = const {},
}) =>
    _document(
      paths: {
        '/products': {
          'get': {
            'parameters': listParameters,
            'responses': _json({
              'type': 'object',
              'properties': {
                'content': {'type': 'array', 'items': _ref('Product')},
              },
            }),
          },
          'post': {
            'requestBody': _body(_ref('CreateProduct')),
            'responses': _json(_ref('Product'), '201'),
          },
        },
        '/products/{id}': {
          'parameters': [_idParam('id')],
          'get': {'responses': _json(_ref('Product'))},
          'put': {
            'requestBody': _body(_ref('UpdateProduct')),
            'responses': _json(_ref('Product')),
          },
          'delete': {
            'responses': {'204': {'description': 'No content'}},
          },
        },
        ...extraPaths,
      },
      schemas: {
        'Product': {
          'type': 'object',
          'required': ['name'],
          'properties': {
            'id': {'type': 'integer', 'format': 'int64'},
            'name': {'type': 'string'},
            ...product,
          },
        },
        'CreateProduct': {
          'type': 'object',
          'properties': {
            'name': {'type': 'string'},
            ...createRequest,
          },
        },
        'UpdateProduct': {
          'type': 'object',
          'properties': {
            'name': {'type': 'string'},
            ...updateRequest,
          },
        },
        ...extraSchemas,
      },
    );

Scaffold _scaffold(Map<String, Object?> doc, {Set<String> only = const {}}) =>
    scaffoldModels(jsonEncode(doc), only: only);

/// The code contains [expected], ignoring whitespace and trailing commas
/// (the formatter chooses the line breaks).
Matcher has(String expected) => predicate<String>(
      (code) => _squash(code).contains(_squash(expected)),
      'contains $expected (ignoring layout)',
    );

String _squash(String code) => code
    .replaceAll(RegExp(r',\s*([\]\)\}])'), r'$1')
    .replaceAll(RegExp(r'\s+'), '');

String _file(Scaffold s, String name) =>
    s.files.firstWhere((f) => f.name == name).content;

void main() {
  group('PF-75 entities', () {
    test('a collection with item path becomes an annotated entity', () {
      final s = _scaffold(_productDocument());
      expect(s.files.map((f) => f.name), ['product.dart']);
      final c = _file(s, 'product.dart');
      expect(c, has("import 'package:prefab_flutter/prefab_flutter.dart';"));
      expect(c, has("part 'product.g.dart';"));
      expect(c, has('@JsonSerializable()\n@Entity()\n@Create()\n@Update()\n@Delete()\nclass Product {'));
      expect(c, has('final int? id;'));
      expect(c, has('@Field()\n  final String name;'));
      expect(c, has('Product({this.id, required this.name});'));
      expect(c, has(r'_$ProductFromJson(json)'));
    });

    test('the output is formatted, valid Dart', () {
      final c = _file(_scaffold(_productDocument()), 'product.dart');
      expect(c, endsWith('}\n'));
      expect(c, isNot(contains('  \n')));
    });

    test('@Entity gets a path only when it differs from the default', () {
      final doc = _productDocument();
      final paths = doc['paths'] as Map<String, Object?>;
      final renamed = {
        for (final e in paths.entries)
          e.key.replaceFirst('/products', '/catalog-items'): e.value,
      };
      doc['paths'] = renamed;
      final c = _file(_scaffold(doc), 'product.dart');
      expect(c, has("@Entity(path: 'catalog-items')"));
    });

    test('a read-only collection has no @Create, @Update or @Delete', () {
      final doc = _document(paths: {
        '/reports': {
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Report')}),
          },
        },
      }, schemas: {
        'Report': {
          'type': 'object',
          'properties': {
            'id': {'type': 'string'},
            'title': {'type': 'string'},
          },
        },
      });
      final c = _file(_scaffold(doc), 'report.dart');
      expect(c, has('@Entity(paged: false)'));
      expect(c, isNot(has('@Create')));
      expect(c, isNot(has('@Delete')));
      expect(c, has('final String? id;'));
    });

    test('a plain array list is not paged, a page object is', () {
      expect(_file(_scaffold(_productDocument()), 'product.dart'),
          isNot(contains('paged:')));
    });

    test('a streaming endpoint adds @Streaming', () {
      final doc = _productDocument(extraPaths: {
        '/products/stream': {
          'get': {
            'responses': {
              '200': {
                'description': 'OK',
                'content': {
                  'text/event-stream': {
                    'schema': {'type': 'string'},
                  },
                },
              },
            },
          },
        },
      });
      expect(_file(_scaffold(doc), 'product.dart'), contains('@Streaming()'));
    });

    test('YAML documents are read', () {
      final s = scaffoldModels('''
openapi: 3.0.1
paths:
  /tags:
    get:
      responses:
        '200':
          description: OK
          content:
            application/json:
              schema:
                type: array
                items:
                  \$ref: '#/components/schemas/Tag'
components:
  schemas:
    Tag:
      type: object
      required: [label]
      properties:
        label:
          type: string
''');
      expect(_file(s, 'tag.dart'), contains('final String label;'));
    });

    test('an entity without schema name is named after its path', () {
      final doc = _document(paths: {
        '/categories': {
          'get': {
            'responses': _json({
              'type': 'array',
              'items': {
                'type': 'object',
                'properties': {'name': {'type': 'string'}},
              },
            }),
          },
        },
      });
      expect(_file(_scaffold(doc), 'category.dart'), contains('class Category {'));
    });
  });

  group('PF-75 id, version and parent', () {
    test('the id path parameter gives @Id and its type', () {
      final doc = _productDocument();
      final paths = doc['paths'] as Map<String, Object?>;
      final item = paths['/products/{id}'] as Map<String, Object?>;
      paths.remove('/products/{id}');
      paths['/products/{sku}'] = {
        ...item,
        'parameters': [
          {
            'name': 'sku',
            'in': 'path',
            'required': true,
            'schema': {'type': 'string'},
          },
        ],
      };
      final schemas = (doc['components'] as Map)['schemas'] as Map;
      ((schemas['Product'] as Map)['properties'] as Map)
        ..remove('id')
        ..['sku'] = {'type': 'string'};
      final c = _file(_scaffold(doc), 'product.dart');
      expect(c, has('@Id()\n  final String? sku;'));
      expect(c, isNot(has('final int? id;')));
    });

    test('a version property gets @Version', () {
      final c = _file(
        _scaffold(_productDocument(product: {
          'version': {'type': 'integer', 'format': 'int32'},
        })),
        'product.dart',
      );
      expect(c, has('@Version()\n  final int? version;'));
    });

    test('a nested collection gets @Parent, even with another id name', () {
      final doc = _productDocument(extraPaths: {
        '/products/{productId}/reviews': {
          'parameters': [_idParam('productId')],
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Review')}),
          },
          'post': {
            'requestBody': _body(_ref('ReviewRequest')),
            'responses': _json(_ref('Review'), '201'),
          },
        },
        '/products/{productId}/reviews/{id}': {
          'parameters': [_idParam('productId'), _idParam('id')],
          'get': {'responses': _json(_ref('Review'))},
        },
      }, extraSchemas: {
        'Review': {
          'type': 'object',
          'required': ['comment'],
          'properties': {
            'id': {'type': 'integer'},
            'comment': {'type': 'string'},
          },
        },
        'ReviewRequest': {
          'type': 'object',
          'properties': {'comment': {'type': 'string'}},
        },
      });
      final s = _scaffold(doc);
      final c = _file(s, 'review.dart');
      expect(c, has("import 'product.dart';"));
      expect(c, has('@Field()\n  @Parent(Product)\n  final int productId;'));
      expect(c, has('required this.productId'));
      expect(c, has('@Create()'));
      expect(c, isNot(has('@Delete()')));
    });
  });

  group('PF-75 fields', () {
    test('types and formats map to Dart types', () {
      final c = _file(
        _scaffold(_productDocument(product: {
          'price': {'type': 'number'},
          'stock': {'type': 'integer'},
          'active': {'type': 'boolean'},
          'releasedOn': {'type': 'string', 'format': 'date'},
          'createdAt': {'type': 'string', 'format': 'date-time'},
          'code': {'type': 'string', 'format': 'uuid'},
        })),
        'product.dart',
      );
      expect(c, has('final double? price;'));
      expect(c, has('final int? stock;'));
      expect(c, has('final bool? active;'));
      expect(c, has('final DateTime? releasedOn;'));
      expect(c, has('final DateTime? createdAt;'));
      expect(c, has('final String? code;'));
    });

    test('required and nullable decide the constructor and the type', () {
      final doc = _productDocument(product: {
        'price': {'type': 'number'},
        'note': {'type': 'string', 'nullable': true},
        'owner': {
          'type': ['string', 'null'],
        },
      });
      (((doc['components'] as Map)['schemas'] as Map)['Product'] as Map)['required'] =
          ['name', 'price', 'note', 'owner'];
      final c = _file(_scaffold(doc), 'product.dart');
      expect(c, has('final double price;'));
      expect(c, has('required this.price'));
      expect(c, has('final String? note;'));
      expect(c, has('final String? owner;'));
      expect(c, has('this.note'));
      expect(c, isNot(has('required this.note')));
    });

    test('snake_case properties get @JsonKey and a camelCase name', () {
      final c = _file(
        _scaffold(_productDocument(product: {
          'unit_price': {'type': 'number'},
        })),
        'product.dart',
      );
      expect(c, has("@JsonKey(name: 'unit_price')\n  final double? unitPrice;"));
    });

    test('readOnly and server-set properties are read-only fields', () {
      final c = _file(
        _scaffold(_productDocument(
          product: {
            'createdAt': {'type': 'string', 'format': 'date-time', 'readOnly': true},
            'internalCode': {'type': 'string'},
            'sku': {'type': 'string'},
            'notes': {'type': 'string'},
          },
          createRequest: {'sku': {'type': 'string'}, 'notes': {'type': 'string'}},
          updateRequest: {'notes': {'type': 'string'}},
        )),
        'product.dart',
      );
      expect(c, has('@Field(readOnly: true)\n  final DateTime? createdAt;'));
      // In neither request body: set by the server.
      expect(c, has('@Field(readOnly: true)\n  final String? internalCode;'));
      // Only in the create request body: create-only.
      expect(c, has('@Field(form: FormOptions(on: {FormMode.create}))\n  final String? sku;'));
      expect(c, has('@Field()\n  final String? notes;'));
    });

    test('free-form objects and nested arrays are kept for JSON but not annotated', () {
      final s = _scaffold(_productDocument(product: {
        'matrix': {
          'type': 'array',
          'items': {'type': 'array', 'items': {'type': 'string'}},
        },
        'extra': {'type': 'object', 'additionalProperties': true},
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('final List<List<String>>? matrix;'));
      expect(c, has('final Map<String, dynamic>? extra;'));
      expect(c, isNot(has('@Field()\n  final List')));
      expect(c, isNot(has('@Field()\n  final Map')));
      expect(s.result.notes.join('\n'), contains('Product.matrix'));
    });

    test('doc comments come from descriptions', () {
      final c = _file(
        _scaffold(_productDocument(product: {
          'name': {'type': 'string', 'description': 'The shelf name.'},
        })),
        'product.dart',
      );
      expect(c, has('/// The shelf name.\n  @Field('));
    });
  });

  group('PF-75 validators and widgets', () {
    Map<String, Object?> doc(Map<String, Object?> props, {List<String> required = const []}) {
      final d = _productDocument(
        product: props,
        createRequest: props,
        updateRequest: props,
      );
      final schemas = (d['components'] as Map)['schemas'] as Map;
      (schemas['CreateProduct'] as Map)['required'] = ['name', ...required];
      (schemas['UpdateProduct'] as Map)['required'] = ['name', ...required];
      return d;
    }

    test('strings: required, length, pattern, email and url', () {
      final c = _file(
        _scaffold(doc({
          'code': {
            'type': 'string',
            'minLength': 2,
            'maxLength': 10,
            'pattern': r'^[A-Z]+$',
          },
          'email': {'type': 'string', 'format': 'email'},
          'site': {'type': 'string', 'format': 'uri'},
        }, required: ['code'])),
        'product.dart',
      );
      expect(c, has('Validator.required'));
      expect(c, has('Validator.minLength(2)'));
      expect(c, has('Validator.maxLength(10)'));
      expect(c, has(r"Validator.pattern(r'^[A-Z]+$')"));
      expect(c, has('Validator.email'));
      expect(c, has('Validator.url'));
    });

    test('numbers: min, max, positive and nonNegative', () {
      final c = _file(
        _scaffold(doc({
          'rating': {'type': 'integer', 'minimum': 1, 'maximum': 5},
          'price': {'type': 'number', 'minimum': 0, 'exclusiveMinimum': true},
          'stock': {'type': 'integer', 'minimum': 0},
        })),
        'product.dart',
      );
      expect(c, has('validators: [Validator.min(1), Validator.max(5)]'));
      expect(c, has('validators: [Validator.positive]'));
      expect(c, has('validators: [Validator.nonNegative]'));
    });

    test('long strings are multiline, password formats are passwords', () {
      final c = _file(
        _scaffold(doc({
          'notes': {'type': 'string', 'maxLength': 1000},
          'secret': {'type': 'string', 'format': 'password'},
        })),
        'product.dart',
      );
      expect(c, has('widget: FieldWidget.multilineText'));
      expect(c, has('widget: FieldWidget.password'));
    });

    test('a bool is never required in the form', () {
      final c = _file(
        _scaffold(doc({'active': {'type': 'boolean'}}, required: ['active'])),
        'product.dart',
      );
      expect(c, has('@Field()\n  final bool? active;'));
    });
  });

  group('PF-75 enums', () {
    test('an inline enum is declared in the entity file', () {
      final c = _file(
        _scaffold(_productDocument(product: {
          'category': {
            'type': 'string',
            'enum': ['OFFICE', 'home-garden', 'misc'],
          },
        })),
        'product.dart',
      );
      expect(c, has('enum ProductCategory {'));
      expect(c, has("@JsonValue('OFFICE')\n  office,"));
      expect(c, has("@JsonValue('home-garden')\n  homeGarden,"));
      expect(c, has('final ProductCategory? category;'));
    });

    test('a component enum goes to enums.dart, exported by the entity', () {
      final s = _scaffold(_productDocument(
        product: {'status': _ref('Status')},
        extraSchemas: {
          'Status': {'type': 'string', 'enum': ['ACTIVE', 'ON_HOLD']},
        },
      ));
      expect(s.files.map((f) => f.name), ['product.dart', 'enums.dart']);
      expect(_file(s, 'enums.dart'), contains('enum Status {'));
      final c = _file(s, 'product.dart');
      expect(c, has("import 'enums.dart';"));
      // The generated .prefab.dart imports only this file.
      expect(c, has("export 'enums.dart';"));
      expect(c, has('final Status? status;'));
    });
  });

  group('PF-75 list query', () {
    test('filters and sort fields come from the list parameters', () {
      final c = _file(
        _scaffold(_productDocument(
          product: {
            'inStock': {'type': 'boolean'},
            'price': {'type': 'number'},
          },
          createRequest: {
            'inStock': {'type': 'boolean'},
            'price': {'type': 'number'},
          },
          updateRequest: {
            'inStock': {'type': 'boolean'},
            'price': {'type': 'number'},
          },
          listParameters: [
            {'name': 'page', 'in': 'query', 'schema': {'type': 'integer'}},
            {'name': 'inStock', 'in': 'query', 'schema': {'type': 'boolean'}},
            {'name': 'name', 'in': 'query', 'schema': {'type': 'string'}},
            {
              'name': 'sort',
              'in': 'query',
              'schema': {
                'type': 'array',
                'items': {
                  'type': 'string',
                  'enum': ['name,asc', 'name,desc', 'price,asc'],
                },
              },
            },
          ],
        )),
        'product.dart',
      );
      expect(c, has('@Field(sortable: true, filterable: true)\n  final String name;'));
      expect(c, has('@Field(filterable: true)\n  final bool? inStock;'));
      expect(c, has('@Field(sortable: true)\n  final double? price;'));
    });
  });

  group('PF-75 operations', () {
    final operation = {
      '/products/{id}/discount': {
        'parameters': [_idParam('id')],
        'post': {
          'requestBody': _body(_ref('DiscountRequest')),
          'responses': _json(_ref('Product')),
        },
      },
      '/products/{id}/discontinue': {
        'parameters': [_idParam('id')],
        'post': {'responses': _json(_ref('Product'))},
      },
    };
    final schemas = {
      'DiscountRequest': {
        'type': 'object',
        'required': ['percent'],
        'properties': {
          'percent': {'type': 'integer', 'minimum': 1, 'maximum': 90},
          'reason': {'type': 'string'},
        },
      },
    };

    test('a named operation becomes @Update(path:) with a parameters class', () {
      final c = _file(
        _scaffold(_productDocument(extraPaths: operation, extraSchemas: schemas)),
        'product.dart',
      );
      expect(c, has("@Update(path: 'discount', parameters: ProductDiscountParameters)"));
      expect(c, has("@Update(path: 'discontinue')"));
      expect(c, has('class ProductDiscountParameters {'));
      expect(c, has('@JsonSerializable(createFactory: false)'));
      expect(c, has('final int percent;'));
      expect(c, has('const ProductDiscountParameters({required this.percent, this.reason});'));
      expect(c, has('Validator.min(1), Validator.max(90)'));
      expect(c, has(r'_$ProductDiscountParametersToJson(this)'));
    });

    test('a PUT operation is reported', () {
      final put = {
        '/products/{id}/archive': {
          'parameters': [_idParam('id')],
          'put': {'responses': _json(_ref('Product'))},
        },
      };
      final s = _scaffold(_productDocument(extraPaths: put));
      expect(s.result.notes.join('\n'), contains("operationMethod to 'PUT'"));
    });
  });

  group('PF-75 selection and errors', () {
    final two = _productDocument(extraPaths: {
      '/tags': {
        'get': {
          'responses': _json({'type': 'array', 'items': _ref('Tag')}),
        },
      },
    }, extraSchemas: {
      'Tag': {
        'type': 'object',
        'properties': {'label': {'type': 'string'}},
      },
    });

    test('--only keeps the named entities', () {
      expect(_scaffold(two).files.map((f) => f.name),
          unorderedEquals(['product.dart', 'tag.dart']));
      expect(_scaffold(two, only: {'tag'}).files.map((f) => f.name), ['tag.dart']);
      expect(_scaffold(two, only: {'tags'}).files.map((f) => f.name), ['tag.dart']);
    });

    test('--only names an unknown entity', () {
      expect(() => _scaffold(two, only: {'order'}),
          throwsA(isA<ScaffoldException>().having((e) => e.message, 'message', contains('No entity named order'))));
    });

    test('--only adds the parents of a nested entity', () {
      final doc = _productDocument(extraPaths: {
        '/products/{productId}/reviews': {
          'parameters': [_idParam('productId')],
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Review')}),
          },
        },
      }, extraSchemas: {
        'Review': {
          'type': 'object',
          'properties': {'comment': {'type': 'string'}},
        },
      });
      expect(_scaffold(doc, only: {'review'}).files.map((f) => f.name),
          unorderedEquals(['product.dart', 'review.dart']));
    });

    test('a document without entities is an error', () {
      expect(() => _scaffold(_document()), throwsA(isA<ScaffoldException>()));
    });

    test('Swagger 2 and non-documents are refused', () {
      expect(() => scaffoldModels('{"swagger": "2.0", "paths": {}}'),
          throwsA(isA<ScaffoldException>().having((e) => e.message, 'message', contains('OpenAPI 3'))));
      expect(() => scaffoldModels('[1, 2]'), throwsA(isA<ScaffoldException>()));
    });
  });

  group('PF-75 writing', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('scaffold_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('files are written once and never overwritten', () {
      final files = _scaffold(_productDocument()).files;
      final first = writeScaffold(files, p.join(dir.path, 'lib', 'models'));
      expect(first.written, hasLength(1));
      final file = File(first.written.single);
      file.writeAsStringSync('// my edits');

      final second = writeScaffold(files, p.join(dir.path, 'lib', 'models'));
      expect(second.written, isEmpty);
      expect(second.skipped, [file.path]);
      expect(file.readAsStringSync(), '// my edits');

      final forced =
          writeScaffold(files, p.join(dir.path, 'lib', 'models'), force: true);
      expect(forced.written, [file.path]);
      expect(file.readAsStringSync(), contains('class Product'));
    });
  });

  test('PF-75 the default @Entity path is the one of EntityManifest', () {
    for (final name in ['Product', 'Category', 'Box', 'ProductOrder', 'Person', 'Day', 'HTTPRequest', 'Bus']) {
      expect(pluralizeKebab(name), EntityManifest.pluralizeKebab(name));
    }
  });

  group('PF-75 command', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('scaffold_cmd'));
    tearDown(() => dir.deleteSync(recursive: true));

    Future<({int code, String out, String err})> run(List<String> args) async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await runScaffoldCommand(args, output: out, errors: err);
      return (code: code, out: '$out', err: '$err');
    }

    test('writes the models, then keeps them; --dry-run writes nothing', () async {
      final doc = File(p.join(dir.path, 'api.json'))
        ..writeAsStringSync(jsonEncode(_productDocument()));
      final out = p.join(dir.path, 'models');

      final dry = await run([doc.path, '--out', out, '--dry-run']);
      expect(dry.code, 0, reason: dry.err);
      expect(dry.out, contains('would write $out/product.dart'));
      expect(Directory(out).existsSync(), isFalse);

      final first = await run([doc.path, '--out', out]);
      expect(first.code, 0, reason: first.err);
      expect(first.out, contains('wrote ${p.join(out, 'product.dart')}'));
      expect(File(p.join(out, 'product.dart')).existsSync(), isTrue);

      final second = await run([doc.path, '--out=$out']);
      expect(second.out, contains('kept ${p.join(out, 'product.dart')}'));
    });

    test('a missing file and an unknown option fail with a message', () async {
      final missing = await run([p.join(dir.path, 'nope.json')]);
      expect(missing.code, 1);
      expect(missing.err, contains('File not found'));
      expect((await run(['x.json', '--bogus'])).code, 64);
      expect((await run([])).code, 64);
    });

    test('the executable runs', () async {
      final result = await Process.run(
          Platform.resolvedExecutable, ['run', 'bin/scaffold.dart', '--help']);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(result.stdout, contains('Usage: dart run prefab_flutter_generator:scaffold'));
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
