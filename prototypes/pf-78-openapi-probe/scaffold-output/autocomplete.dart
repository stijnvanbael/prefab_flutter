// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

part 'autocomplete.g.dart';

@JsonSerializable()
@Entity(path: 'autocomplete', paged: false)
class Autocomplete {
  final String? id;

  Autocomplete({this.id});

  factory Autocomplete.fromJson(Map<String, dynamic> json) =>
      _$AutocompleteFromJson(json);
  Map<String, dynamic> toJson() => _$AutocompleteToJson(this);
}
