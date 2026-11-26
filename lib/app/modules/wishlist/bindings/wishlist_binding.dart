
import 'package:get/get.dart';
import 'package:kicks_store/app/data/repository/product_repository.dart';
import '../controllers/wishlist_controller.dart';

class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WishlistController>(
      () => WishlistController(
        repository: Get.find<ProductRepository>(),
      ),
    );
  }
}
