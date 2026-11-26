
import 'package:hive_ce/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final int price;

  @HiveField(4)
  final double rating;

  @HiveField(5)
  final int reviewCount;

  @HiveField(6)
  final String imageUrl;

  @HiveField(7)
  final String description;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.description,
  });

  String get formattedPrice {
    final value = price.toString();
    final result = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);

      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    const usdToIdr = 16000;

    return ProductModel(
      id: (json['id'] ?? '').toString(),
      name: (json['title'] ?? 'Sepatu Tanpa Nama').toString(),
      category: (json['category'] ?? 'Lifestyle').toString(),
      price: ((json['price'] as num?) ?? 0).toDouble().round() * usdToIdr,
      rating: ((json['rating'] as num?) ?? 0).toDouble(),
      reviewCount: (json['reviews'] is List)
          ? (json['reviews'] as List).length
          : 0,
      imageUrl: (json['thumbnail'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'].toString(),
      name: map['name'],
      category: map['category'],
      price: (map['price'] as num).toInt(),
      rating: (map['rating'] as num).toDouble(),
      reviewCount: map['reviewCount'],
      imageUrl: map['imageUrl'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
