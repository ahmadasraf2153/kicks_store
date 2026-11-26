
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  List<ProductModel> getCachedProducts();

  Future<void> saveToWishlist(ProductModel product);
  Future<void> removeFromWishlist(String productId);
  List<ProductModel> getWishlist();

  bool isFavorite(String productId);
  Stream<BoxEvent> watchWishlist();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final Box<ProductModel> productsBox;
  final Box<ProductModel> wishlistBox;

  ProductLocalDataSourceImpl({
    required this.productsBox,
    required this.wishlistBox,
  });

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final entries = {
      for (final product in products) product.id: product,
    };

    await productsBox.putAll(entries);
  }

  @override
  List<ProductModel> getCachedProducts() {
    return productsBox.values.toList();
  }

  @override
  Future<void> saveToWishlist(ProductModel product) async {
    await wishlistBox.put(product.id, product);
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    await wishlistBox.delete(productId);
  }

  @override
  List<ProductModel> getWishlist() {
    return wishlistBox.values.toList();
  }

  @override
  bool isFavorite(String productId) {
    return wishlistBox.containsKey(productId);
  }

  @override
  Stream<BoxEvent> watchWishlist() {
    return wishlistBox.watch();
  }
}
