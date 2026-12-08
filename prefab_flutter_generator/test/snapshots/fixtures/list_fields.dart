import 'package:prefab_flutter/prefab_flutter.dart';

enum Channel { email, sms, push }

@Entity(title: 'Campaign', path: 'campaigns')
@Create()
@Update()
class Campaign {
  final int? id;
  @Field()
  final String name;
  @Field(on: {Place.detail, Place.form})
  final List<String>? tags;
  @Field(
    on: {Place.detail, Place.form},
    form: FormOptions(validators: [Validator.required]),
  )
  final List<String> keywords;
  @Field(on: {Place.detail, Place.form})
  final List<Channel>? channels;
  @Field(on: {Place.detail, Place.form})
  final List<Channel> fallbacks;
  @Field(on: {Place.detail})
  final List<int>? weights;
  Campaign({
    this.id,
    required this.name,
    this.tags,
    required this.keywords,
    this.channels,
    required this.fallbacks,
    this.weights,
  });
  factory Campaign.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
