import 'package:prefab_flutter/prefab_flutter.dart';

@Entity(title: 'Product', path: 'products')
@Destination(icon: 'inventory_2', order: 1)
class Product {
  final int? id;
  @Field()
  final String name;
  Product({this.id, required this.name});
  factory Product.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

@Entity(title: 'Review', path: 'reviews')
class Review {
  final int? id;
  @Parent(Product)
  @Field(on: {})
  final int productId;
  @Field()
  final String text;
  Review({this.id, required this.productId, required this.text});
  factory Review.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

@Entity(title: 'Audit entry', path: 'audit-entries')
@Destination(enabled: false)
class AuditEntry {
  final int? id;
  @Field()
  final String message;
  AuditEntry({this.id, required this.message});
  factory AuditEntry.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

@Entity(title: 'Order', path: 'orders')
class Order {
  final int? id;
  @Field()
  final String number;
  Order({this.id, required this.number});
  factory Order.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
