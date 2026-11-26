
import 'package:get/get.dart';
import 'package:kicks_store/app/core/network/dio_client.dart';
import 'package:kicks_store/app/data/local/product_local_datasource.dart';
import 'package:kicks_store/app/data/local/storage_service.dart';
import 'package:kicks_store/app/data/remote/product_remote_datasource.dart';
import 'package:kicks_store/app/data/repository/product_repository.dart';
import 'package:kicks_store/app/modules/cart/controllers/cart_controller.dart';
import 'package:kicks_store/app/modules/home/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CartController>(() => CartController(), fenix: true);

    Get.lazyPut<DioClient>(() => DioClient());

    Get.lazyPut<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(dioClient: Get.find<DioClient>()),
    );

    Get.lazyPut<ProductLocalDataSource>(
      () {
        final storage = Get.find<StorageService>();

        return ProductLocalDataSourceImpl(
          productsBox: storage.productsBox,
          wishlistBox: storage.wishlistBox,
        );
      },
    );

    Get.lazyPut<ProductRepository>(
      () => ProductRepository(
        remoteDataSource: Get.find<ProductRemoteDataSource>(),
        localDataSource: Get.find<ProductLocalDataSource>(),
      ),
    );

    Get.lazyPut<HomeController>(
      () => HomeController(repository: Get.find<ProductRepository>()),
    );
  }
}
