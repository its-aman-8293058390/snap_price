import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  final String barcode;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? brand;

  @HiveField(3)
  final String? imageUrl;

  @HiveField(4)
  final String? description;

  @HiveField(5)
  final String? price;

  @HiveField(6)
  final String? weight;

  @HiveField(7)
  final List<String>? ingredients;

  @HiveField(8)
  final DateTime scannedAt;

  @HiveField(9)
  final bool isWishlisted;

  Product({
    required this.barcode,
    required this.name,
    this.brand,
    this.imageUrl,
    this.description,
    this.price,
    this.weight,
    this.ingredients,
    DateTime? scannedAt,
    this.isWishlisted = false,
  }) : scannedAt = scannedAt ?? DateTime.now();

  Product copyWith({
    String? barcode,
    String? name,
    String? brand,
    String? imageUrl,
    String? description,
    String? price,
    String? weight,
    List<String>? ingredients,
    DateTime? scannedAt,
    bool? isWishlisted,
  }) {
    return Product(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      price: price ?? this.price,
      weight: weight ?? this.weight,
      ingredients: ingredients ?? this.ingredients,
      scannedAt: scannedAt ?? this.scannedAt,
      isWishlisted: isWishlisted ?? this.isWishlisted,
    );
  }
}
