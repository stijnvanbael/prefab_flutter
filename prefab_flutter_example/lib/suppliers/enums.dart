// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';

enum SupplierStatus {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('ON_HOLD')
  onHold,
  @JsonValue('BLOCKED')
  blocked,
}
