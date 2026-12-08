import 'dart:convert';

import 'package:prefab_flutter_generator/src/scaffold/check.dart';
import 'package:prefab_flutter_generator/src/scaffold/scaffold.dart';
import 'package:test/test.dart';

// PF-79: arrays, objects and references of an OpenAPI document.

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

/// `/products` (list, create, get, update, delete, `discount`) whose schemas
/// take [product] properties; the create and update bodies carry those in
/// [body] (default: all of them).
Map<String, Object?> _document(
  Map<String, Object?> product, {
  Map<String, Object?>? body,
  List<String> required = const [],
  Map<String, Object?> schemas = const {},
  Map<String, Object?> discount = const {},
  Map<String, Object?> extraPaths = const {},
}) {
  final request = {
    'type': 'object',
    'properties': {'name': {'type': 'string'}, ...(body ?? product)},
  };
  return {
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
      if (discount.isNotEmpty)
        '/products/{id}/discount': {
          'parameters': [_idParam('id')],
          'post': {
            'requestBody': _body({'type': 'object', 'properties': discount}),
            'responses': {'204': {'description': 'No content'}},
          },
        },
      ...extraPaths,
    },
    'components': {
      'schemas': {
        'Product': {
          'type': 'object',
          'required': required,
          'properties': {
            'id': {'type': 'integer', 'format': 'int64'},
            'name': {'type': 'string'},
            ...product,
          },
        },
        'CreateProduct': request,
        'UpdateProduct': request,
        ...schemas,
      },
    },
  };
}

Scaffold _scaffold(Map<String, Object?> doc, {Set<String> only = const {}}) =>
    scaffoldModels(jsonEncode(doc), only: only);

Matcher has(String expected) => predicate<String>(
      (code) => _squash(code).contains(_squash(expected)),
      'contains $expected (ignoring layout)',
    );

String _squash(String code) => code
    .replaceAll(RegExp(r',\s*([\]\)\}])'), r'$1')
    .replaceAll(RegExp(r'\s+'), '');

String _file(Scaffold s, String name) =>
    s.files.firstWhere((f) => f.name == name).content;

const _strings = {
  'type': 'array',
  'items': {'type': 'string'},
};

void main() {
  group('PF-79 arrays', () {
    test('an array of strings is edited as tags in the detail and form', () {
      final c = _file(_scaffold(_document({'tags': _strings})), 'product.dart');
      expect(c, has('@Field(on: {Place.detail, Place.form})\n  final List<String>? tags;'));
      expect(c, isNot(has('FieldWidget.')));
    });

    test('an array of an inline enum declares the enum and is a list of it',
        () {
      final s = _scaffold(_document({
        'channels': {
          'type': 'array',
          'items': {
            'type': 'string',
            'enum': ['EMAIL', 'PHONE'],
          },
        },
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('enum ProductChannel {'));
      expect(c, has('@JsonValue(\'EMAIL\')\n  email,'));
      expect(c, has('@Field(on: {Place.detail, Place.form})\n  final List<ProductChannel>? channels;'));
    });

    test('an array of a component enum uses enums.dart', () {
      final s = _scaffold(_document({
        'statuses': {
          'type': 'array',
          'items': _ref('Status'),
        },
      }, schemas: {
        'Status': {
          'type': 'string',
          'enum': ['A', 'B'],
        },
      }));
      expect(s.files.map((f) => f.name), contains('enums.dart'));
      final c = _file(s, 'product.dart');
      expect(c, has("import 'enums.dart';"));
      expect(c, has('final List<Status>? statuses;'));
      expect(c, has('@Field(on: {Place.detail, Place.form})'));
    });

    test('an array of numbers is shown, not edited, and a note says so', () {
      final s = _scaffold(_document({
        'scores': {
          'type': 'array',
          'items': {'type': 'integer'},
        },
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('@Field(on: {Place.detail})\n  final List<int>? scores;'));
      expect(s.result.notes.join('\n'),
          contains('Product.scores (List<int>) is shown'));
    });

    test('an array that only the server writes is read-only', () {
      final s = _scaffold(_document(
        {'tags': _strings},
        body: {},
      ));
      final c = _file(s, 'product.dart');
      expect(c, has('@Field(on: {Place.detail}, readOnly: true)\n  final List<String>? tags;'));
    });

    test('minItems makes Validator.required, a required array stays empty-able',
        () {
      final s = _scaffold(_document({
        'tags': {..._strings, 'minItems': 1},
        'labels': _strings,
      }, required: ['labels']));
      final c = _file(s, 'product.dart');
      expect(c, has('@Field(on: {Place.detail, Place.form}, '
          'form: FormOptions(validators: [Validator.required]))\n'
          '  final List<String>? tags;'));
      expect(c, has('@Field(on: {Place.detail, Place.form})\n'
          '  final List<String> labels;'));
    });

    test('an array of arrays and an array without items stay unannotated',
        () {
      final s = _scaffold(_document({
        'matrix': {'type': 'array', 'items': _strings},
        'anything': {'type': 'array'},
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('final List<List<String>>? matrix;'));
      expect(c, has('final List<Object>? anything;'));
      expect(c, isNot(has('@Field(on: {Place.detail})')));
    });

    test('an array in a parameters class is a tags field of the form', () {
      final s = _scaffold(_document({}, discount: {
        'reasons': _strings,
        'when': {
          'type': 'object',
          'properties': {'day': {'type': 'string'}},
        },
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('@Field()\n  final List<String>? reasons;'));
      // An object cannot be edited in the form of the operation.
      expect(c, has('final ProductWhen? when;'));
      expect(c, isNot(has('@Field()\n  final ProductWhen')));
    });
  });

  group('PF-79 objects', () {
    final dimensions = {
      'type': 'object',
      'required': ['width'],
      'properties': {
        'width': {'type': 'number'},
        'unit': {'type': 'string', 'enum': ['CM', 'INCH']},
        'notes': _strings,
      },
    };

    test('an inline object becomes a class in the entity file', () {
      final s = _scaffold(_document({'dimensions': dimensions}));
      final c = _file(s, 'product.dart');
      expect(c, has('@JsonSerializable()\nclass ProductDimensions {'));
      expect(c, has('final double width;'));
      expect(c, has('final ProductDimensionsUnit? unit;'));
      expect(c, has('enum ProductDimensionsUnit {'));
      expect(c, has('final List<String>? notes;'));
      expect(c, has('const ProductDimensions({required this.width, this.unit, this.notes});'));
      expect(c, has(r'_$ProductDimensionsFromJson(json)'));
      // Its fields are plain Dart: the screens show the object as one value.
      expect(c, isNot(has('@Field(on: {Place.detail})\n  final double')));
      expect(c, has('@Field(on: {Place.detail})\n  final ProductDimensions? dimensions;'));
    });

    test('the class summarises its values in toString()', () {
      final c = _file(_scaffold(_document({'dimensions': dimensions})),
          'product.dart');
      expect(c, has('String toString() => [width, unit?.name, notes?.join(\', \')].nonNulls.join(\', \');'));
    });

    test('a component object goes to embedded.dart, shared by entities', () {
      final s = _scaffold(_document({
        'address': _ref('Address'),
        'billing': _ref('Address'),
      }, schemas: {
        'Address': {
          'type': 'object',
          'properties': {
            'street': {'type': 'string'},
            'zip_code': {'type': 'string'},
            'country': _ref('Country'),
          },
        },
        'Country': {
          'type': 'string',
          'enum': ['BE', 'NL'],
        },
      }));
      expect(s.files.map((f) => f.name),
          unorderedEquals(['product.dart', 'enums.dart', 'embedded.dart']));
      final e = _file(s, 'embedded.dart');
      expect(e, has("import 'enums.dart';"));
      expect(e, has("part 'embedded.g.dart';"));
      expect(e, has('class Address {'));
      expect(e, has("@JsonKey(name: 'zip_code')\n  final String? zipCode;"));
      expect(e, has('final Country? country;'));
      final c = _file(s, 'product.dart');
      expect(c, has("import 'embedded.dart';"));
      expect(c, isNot(has('class Address')));
      expect(c, has('@Field(on: {Place.detail})\n  final Address? address;'));
      expect(c, has('@Field(on: {Place.detail})\n  final Address? billing;'));
    });

    test('a schema that refers to itself is one class', () {
      final s = _scaffold(_document({'node': _ref('Node')}, schemas: {
        'Node': {
          'type': 'object',
          'properties': {
            'label': {'type': 'string'},
            'children': {'type': 'array', 'items': _ref('Node')},
          },
        },
      }));
      final e = _file(s, 'embedded.dart');
      expect(e, has('final List<Node>? children;'));
      expect(RegExp('class Node ').allMatches(e), hasLength(1));
    });

    test('an array of objects is a displayed list of the class', () {
      final s = _scaffold(_document({
        'parts': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {'code': {'type': 'string'}},
          },
        },
      }));
      final c = _file(s, 'product.dart');
      expect(c, has('class ProductPart {'));
      expect(c, has('@Field(on: {Place.detail})\n  final List<ProductPart>? parts;'));
    });

    test('an object in no request body is read-only', () {
      final c = _file(
        _scaffold(_document({'audit': dimensions}, body: {})),
        'product.dart',
      );
      expect(c, has('@Field(on: {Place.detail}, readOnly: true)\n  final ProductAudit? audit;'));
    });

    test('an object without properties stays a map without @Field', () {
      final c = _file(
        _scaffold(_document({
          'extra': {'type': 'object', 'additionalProperties': true},
        })),
        'product.dart',
      );
      expect(c, has('final Map<String, dynamic>? extra;'));
    });

    test('a shared class named like an entity is renamed, with a note', () {
      final s = _scaffold(_document({
        'category': _ref('Category'),
      }, schemas: {
        'Category': {
          'type': 'object',
          'properties': {
            'id': {'type': 'integer'},
            'title': {'type': 'string'},
          },
        },
      }, extraPaths: {
        '/categories': {
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Category')}),
          },
        },
      }));
      expect(s.result.entities.map((e) => e.className),
          containsAll(['Product', 'Category']));
      final c = _file(s, 'product.dart');
      expect(c, has('final CategoryValue? category;'));
      expect(_file(s, 'embedded.dart'), has('class CategoryValue {'));
      expect(s.result.notes.join('\n'), contains('CategoryValue'));
    });

    test('--only writes embedded.dart only for what the entities use', () {
      final doc = _document({'address': _ref('Address')}, schemas: {
        'Address': {
          'type': 'object',
          'properties': {'street': {'type': 'string'}},
        },
        'Other': {
          'type': 'object',
          'properties': {'x': {'type': 'string'}},
        },
      });
      final s = _scaffold(doc, only: {'Product'});
      expect(_file(s, 'embedded.dart'), isNot(has('class Other')));
      expect(_file(s, 'embedded.dart'), has('class Address'));
    });
  });

  group('PF-79 references', () {
    test('a string named after an entity is noted as a probable reference',
        () {
      final s = _scaffold(_document({
        'supplierId': {'type': 'string'},
        'category': {'type': 'string'},
        'comment': {'type': 'string'},
      }, extraPaths: {
        '/suppliers': {
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Supplier')}),
          },
        },
        '/categories': {
          'get': {
            'responses': _json({'type': 'array', 'items': _ref('Category')}),
          },
        },
      }, schemas: {
        'Supplier': {
          'type': 'object',
          'properties': {'name': {'type': 'string'}},
        },
        'Category': {
          'type': 'object',
          'properties': {'name': {'type': 'string'}},
        },
      }));
      final notes = s.result.notes.join('\n');
      expect(notes, contains('Product.supplierId looks like a reference to Supplier'));
      expect(notes, contains('Product.category looks like a reference to Category'));
      expect(notes, isNot(contains('Product.comment')));
      expect(notes, contains('PF-91'));
      // Still a plain, editable field.
      final c = _file(s, 'product.dart');
      expect(c, has('@Field()\n  final String? supplierId;'));
    });
  });

  group('PF-79 drift check', () {
    ModelSources models(Scaffold s) => {for (final f in s.files) f.name: f.content};

    test('scaffolded lists, enums and classes do not drift', () {
      final s = _scaffold(_document({
        'tags': _strings,
        'address': _ref('Address'),
        'parts': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {'code': {'type': 'string'}},
          },
        },
      }, schemas: {
        'Address': {
          'type': 'object',
          'properties': {'street': {'type': 'string'}},
        },
      }));
      final report = checkDrift(s.result, models(s));
      expect(report.hasDrift, isFalse, reason: report.format());
    });

    test('your own class for an object is not drift, a missing field is', () {
      final doc = _document({'address': _ref('Address'), 'tags': _strings},
          schemas: {
            'Address': {
              'type': 'object',
              'properties': {'street': {'type': 'string'}},
            },
          });
      final s = _scaffold(doc);
      final sources = {
        ...models(s),
        'product.dart': _file(s, 'product.dart')
            .replaceAll('Address?', 'PostalAddress?'),
      };
      expect(checkDrift(s.result, sources).hasDrift, isFalse);
      final without = {
        ...models(s),
        'product.dart': _file(s, 'product.dart')
            .replaceAll(RegExp(r'final List<String>\? tags;'), ''),
      };
      expect(checkDrift(s.result, without).hasDrift, isTrue);
    });
  });
}
