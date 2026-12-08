// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

import 'product_response.dart';

part 'review_response.g.dart';

@JsonSerializable()
@Entity(path: 'reviews')
@Create()
@Delete()
class ReviewResponse {
  final String? id;

  @Version()
  final int? version;

  @Field()
  @Parent(ProductResponse)
  final String productId;

  @Field(readOnly: true)
  final String? product;

  @Field()
  final int? rating;

  @Field(form: FormOptions(validators: [Validator.required]))
  final String? text;

  ReviewResponse(
      {this.id,
      this.version,
      required this.productId,
      this.product,
      this.rating,
      this.text});

  factory ReviewResponse.fromJson(Map<String, dynamic> json) =>
      _$ReviewResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewResponseToJson(this);
}
