
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kicks_store/app/data/models/product_model.dart';
import 'package:kicks_store/app/data/repository/product_repository.dart';
import 'package:kicks_store/app/modules/cart/controllers/cart_controller.dart';

class WishlistController extends GetxController {
  final ProductRepository repository;

  WishlistController({required this.repository});

  final cartController = Get.find<CartController>();

  final wishlistProducts = <ProductModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  void loadWishlist() {
    wishlistProducts.assignAll(repository.getWishlist());
  }

  Future<void> removeFromWishlist(String id) async {
    final product = wishlistProducts.firstWhereOrNull(
      (item) => item.id == id,
    );

    if (product == null) return;

    await repository.toggleWishlist(product);
    loadWishlist();

    Get.snackbar('Wishlist', 'Produk berhasil dihapus');
  }

  Future<void> clearWishlist() async {
    await repository.clearWishlist();
    loadWishlist();

    Get.snackbar('Wishlist', 'Semua wishlist berhasil dihapus');
  }

  void confirmClearWishlist() {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Semua Wishlist?'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus semua produk dari wishlist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await clearWishlist();
            },
            child: const Text(
              'Hapus Semua',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product, size: 42);
  }

  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product);
  }
}
