import 'package:kicks_store/app/core/network/dio_exception.dart';
import 'package:kicks_store/app/core/network/result.dart';
import 'package:kicks_store/app/data/models/product_model.dart';
import 'package:kicks_store/app/data/remote/product_remote_datasource.dart';

class ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepository({required this.remoteDataSource});

  Future<Result<List<ProductModel>, String>> getProducts() async {
    try {
      final products = await remoteDataSource.getProducts();
      return Success(data: products);
    } catch (error) {
      return Failure(error: ErrorHandler.handleError(error));
    }
  }
}
