// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

import 'embedded.dart';
import 'enums.dart';

export 'enums.dart';

part 'supplier.g.dart';

enum SupplierChannel {
  @JsonValue('EMAIL')
  email,
  @JsonValue('PHONE')
  phone,
  @JsonValue('PORTAL')
  portal,
}

@JsonSerializable()
class SupplierAudit {
  final String? auditor;

  final bool? passed;

  const SupplierAudit({this.auditor, this.passed});

  factory SupplierAudit.fromJson(Map<String, dynamic> json) =>
      _$SupplierAuditFromJson(json);
  Map<String, dynamic> toJson() => _$SupplierAuditToJson(this);

  @override
  String toString() => [auditor, passed].nonNulls.join(', ');
}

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

  @Field(on: {Place.detail})
  final Address? address;

  @Field(on: {Place.detail, Place.form})
  final List<String>? tags;

  @Field(on: {Place.detail, Place.form})
  final List<SupplierChannel>? channels;

  @Field(on: {Place.detail}, readOnly: true)
  final List<int>? qualityScores;

  @Field(on: {Place.detail}, readOnly: true)
  final SupplierAudit? audit;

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
      this.channels,
      this.qualityScores,
      this.audit,
      required this.createdAt,
      this.vatNumber});

  factory Supplier.fromJson(Map<String, dynamic> json) =>
      _$SupplierFromJson(json);
  Map<String, dynamic> toJson() => _$SupplierToJson(this);
}
