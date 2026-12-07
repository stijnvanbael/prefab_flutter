// Scaffolded from an OpenAPI document by
// `dart run prefab_flutter_generator:scaffold`. This file is yours: edit it
// freely (labels, widgets, validators, `on:` places). The command never
// overwrites it.

import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

import 'supplier.dart';

part 'contact.g.dart';

@JsonSerializable()
@Entity(paged: false)
@Create()
@Update()
@Delete()
class Contact {
  final int? id;

  @Field()
  @Parent(Supplier)
  final int supplierId;

  @Field(form: FormOptions(validators: [Validator.required]))
  final String name;

  @Field(
      form: FormOptions(validators: [Validator.pattern(r'^\+?[0-9 ]{6,15}$')]))
  final String? phone;

  @Field(form: FormOptions(validators: [Validator.email]))
  final String? email;

  Contact(
      {this.id,
      required this.supplierId,
      required this.name,
      this.phone,
      this.email});

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);
  Map<String, dynamic> toJson() => _$ContactToJson(this);
}
