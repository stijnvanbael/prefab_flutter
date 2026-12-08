// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

part 'category_response.g.dart';

@JsonSerializable()
@Entity(path: 'categories')
@Create()
class CategoryResponse {
  final String? id;

  @Version()
  final int? version;

  @Field(form: FormOptions(validators: [Validator.required]))
  final String? name;

  CategoryResponse({this.id, this.version, this.name});

  factory CategoryResponse.fromJson(Map<String, dynamic> json) =>
      _$CategoryResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryResponseToJson(this);
}
