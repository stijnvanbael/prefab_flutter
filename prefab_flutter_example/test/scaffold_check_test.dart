import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prefab_flutter_generator/src/scaffold/check.dart';
import 'package:prefab_flutter_generator/src/scaffold/scaffold.dart';

/// PF-76: `dart run prefab_flutter_generator:scaffold openapi/suppliers.json
/// --out lib/suppliers --check` compares the scaffolded models with the
/// document without writing anything.
DriftReport _check(Map<String, Object?> document) => checkDrift(
      scaffoldModels(jsonEncode(document)).result,
      readModelSources('lib/suppliers'),
    );

Map<String, Object?> _document() =>
    jsonDecode(File('openapi/suppliers.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  test('PF-76 the models in lib/suppliers match the document', () {
    final report = _check(_document());
    expect(report.hasDrift, isFalse, reason: report.format());
  });

  test('PF-76 a newer document with a new property and a removed operation '
      'is reported', () {
    final document = _document();
    final schemas = (document['components'] as Map)['schemas'] as Map;
    // The backend added a property to Supplier ...
    ((schemas['Supplier'] as Map)['properties'] as Map)['taxCountry'] = {
      'type': 'string',
    };
    // ... and no longer answers DELETE on a supplier.
    ((document['paths'] as Map)['/suppliers/{id}'] as Map).remove('delete');

    final report = _check(document);
    expect(report.hasDrift, isTrue);
    expect(report.differences.keys, ['Supplier']);
    expect(report.differences['Supplier'], unorderedEquals([
      contains('property taxCountry (String?) is in the document, but not '
          'in the model'),
      contains('the model has @Delete, but the document has no delete'),
    ]));
  });
}
