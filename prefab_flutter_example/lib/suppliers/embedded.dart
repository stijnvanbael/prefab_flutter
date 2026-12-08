// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';

part 'embedded.g.dart';

@JsonSerializable()
class Address {
  final String? street;

  final String? city;

  const Address({this.street, this.city});

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);
  Map<String, dynamic> toJson() => _$AddressToJson(this);

  @override
  String toString() => [street, city].nonNulls.join(', ');
}
