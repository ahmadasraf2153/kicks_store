
import 'package:kicks_store/app/core/network/dio_exception.dart';
import 'package:kicks_store/app/core/network/result.dart';
import 'package:kicks_store/app/data/local/product_local_datasource.dart';
import 'package:kicks_store/app/data/models/product_model.dart';
import 'package:kicks_store/app/data/remote/product_remote_datasource.dart';

class ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  Future<Result<List<ProductModel>, String>> getProducts() async {
    try {
      final products = await remoteDataSource.getProducts();

      await localDataSource.cacheProducts(products);

      return Success(data: products);
    } catch (error) {
      final cachedProducts = localDataSource.getCachedProducts();

      if (cachedProducts.isNotEmpty) {
        return Success(data: cachedProducts);
      }

      return Failure(error: ErrorHandler.handleError(error));
    }
  }

  List<ProductModel> getWishlist() {
    return localDataSource.getWishlist();
  }

  Future<void> toggleWishlist(ProductModel product) async {
    if (localDataSource.isFavorite(product.id)) {
      await localDataSource.removeFromWishlist(product.id);
    } else {
      await localDataSource.saveToWishlist(product);
    }
  }

  bool isFavorite(String productId) {
    return localDataSource.isFavorite(productId);
  }

  Future<void> clearWishlist() async {
    for (final product in localDataSource.getWishlist()) {
      await localDataSource.removeFromWishlist(product.id);
    }
  }
}


