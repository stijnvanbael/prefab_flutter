// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

part 'product_response.g.dart';

enum ProductResponseStatus {
  @JsonValue('DRAFT')
  draft,
  @JsonValue('PUBLISHED')
  published,
  @JsonValue('RETIRED')
  retired,
}

/// The parameters of an operation: a form with these fields opens,
/// and its JSON is the request body.
@JsonSerializable(createFactory: false)
class ProductResponsePriceParameters {
  @Field(
      form: FormOptions(validators: [Validator.required, Validator.positive]))
  final double price;
  const ProductResponsePriceParameters({required this.price});

  Map<String, dynamic> toJson() => _$ProductResponsePriceParametersToJson(this);
}

@JsonSerializable()
@Entity(path: 'products')
@Create()
@Update()
@Delete()
@Update(path: 'price', parameters: ProductResponsePriceParameters)
class ProductResponse {
  final String? id;

  @Version()
  final int? version;

  @Field(form: FormOptions(validators: [Validator.required]))
  final String? name;

  @Field()
  final String? description;

  @Field(
      filterable: true,
      form:
          FormOptions(validators: [Validator.required], on: {FormMode.create}))
  final String? brand;

  @Field(
      filterable: true,
      form:
          FormOptions(validators: [Validator.required], on: {FormMode.create}))
  final String? category;

  @Field(
      form:
          FormOptions(validators: [Validator.required], on: {FormMode.create}))
  final double? price;

  @Field(form: FormOptions(on: {FormMode.create}))
  final int? stock;

  @Field(readOnly: true)
  final bool? active;

  @Field(form: FormOptions(on: {FormMode.create}))
  final ProductResponseStatus? status;

  @Field(form: FormOptions(on: {FormMode.create}))
  final DateTime? availableFrom;

  @Field(form: FormOptions(on: {FormMode.create}))
  final String? contact;

  ProductResponse(
      {this.id,
      this.version,
      this.name,
      this.description,
      this.brand,
      this.category,
      this.price,
      this.stock,
      this.active,
      this.status,
      this.availableFrom,
      this.contact});

  factory ProductResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ProductResponseToJson(this);
}
