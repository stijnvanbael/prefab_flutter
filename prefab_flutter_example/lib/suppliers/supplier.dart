// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

import 'enums.dart';

export 'enums.dart';

part 'supplier.g.dart';

/// The parameters of an operation: a form with these fields opens,
/// and its JSON is the request body.
@JsonSerializable(createFactory: false)
class SupplierBlockParameters {
  @Field(
      form:
          FormOptions(validators: [Validator.required, Validator.minLength(5)]))
  final String reason;
  const SupplierBlockParameters({required this.reason});

  Map<String, dynamic> toJson() => _$SupplierBlockParametersToJson(this);
}

/// A company we buy from.
@JsonSerializable()
@Entity()
@Create()
@Update()
@Delete()
@Update(path: 'block', parameters: SupplierBlockParameters)
class Supplier {
  final int? id;

  @Version()
  final int? version;

  @Field(
      sortable: true,
      form: FormOptions(validators: [
        Validator.required,
        Validator.minLength(2),
        Validator.maxLength(80)
      ]))
  final String name;

  @Field(form: FormOptions(validators: [Validator.email]))
  final String? email;

  @Field(form: FormOptions(validators: [Validator.url]))
  final String? website;

  @Field(filterable: true, form: FormOptions(validators: [Validator.required]))
  final SupplierStatus status;

  @Field(
      sortable: true,
      form: FormOptions(validators: [Validator.min(1), Validator.max(5)]))
  final int? rating;

  @Field(
      form: FormOptions(
          widget: FieldWidget.multilineText,
          validators: [Validator.maxLength(1000)]))
  final String? notes;

  @Field(form: FormOptions(validators: [Validator.nonNegative]))
  @JsonKey(name: 'payment_terms_days')
  final int? paymentTermsDays;

  final Map<String, dynamic>? address;

  final List<String>? tags;

  @Field(sortable: true, readOnly: true)
  final DateTime createdAt;

  @Field(
      form: FormOptions(
          validators: [Validator.pattern(r'^[A-Z]{2}[0-9A-Z]{8,12}$')],
          on: {FormMode.create}))
  final String? vatNumber;

  Supplier(
      {this.id,
      this.version,
      required this.name,
      this.email,
      this.website,
      required this.status,
      this.rating,
      this.notes,
      this.paymentTermsDays,
      this.address,
      this.tags,
      required this.createdAt,
      this.vatNumber});

  factory Supplier.fromJson(Map<String, dynamic> json) =>
      _$SupplierFromJson(json);
  Map<String, dynamic> toJson() => _$SupplierToJson(this);
}
