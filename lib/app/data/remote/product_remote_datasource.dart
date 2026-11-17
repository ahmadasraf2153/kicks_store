import 'package:kicks_store/app/core/network/dio_client.dart';
import 'package:kicks_store/app/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final DioClient dioClient;

  ProductRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<List<ProductModel>> getProducts() async {
    final response = await dioClient.dio.get('/products/category/mens-shoes');

    final products = response.data['products'] as List;

    return products
        .map(
          (product) => ProductModel.fromJson(product as Map<String, dynamic>),
        )
        .toList();
  }
}
