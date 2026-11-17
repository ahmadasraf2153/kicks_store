import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kicks_store/app/core/network/result.dart';
import 'package:kicks_store/app/data/models/product_model.dart';
import 'package:kicks_store/app/data/repository/product_repository.dart';
import 'package:kicks_store/app/modules/cart/controllers/cart_controller.dart';

class HomeController extends GetxController {
  final ProductRepository repository;

  HomeController({required this.repository});

  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;
  final products = <ProductModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  CartController get cartController => Get.find<CartController>();

  final categories = ['Semua', 'Running', 'Casual', 'Sport'];

  List<ProductModel> get filteredProducts {
    if (selectedCategory.value == 'Semua') {
      return products;
    }

    return products
        .where(
          (product) =>
              product.category.toLowerCase() ==
              selectedCategory.value.toLowerCase(),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await repository.getProducts();

      switch (result) {
        case Success(data: final remoteProducts):
          products.assignAll(remoteProducts);

          Get.snackbar(
            'Katalog Berhasil Diperbarui',
            'Berhasil mengunduh ${remoteProducts.length} sepatu terbaru dari server!',
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
          );

        case Failure(error: final error):
          errorMessage.value = error;

          if (products.isNotEmpty) {
            Get.snackbar(
              'Mode Offline',
              'Koneksi ke server terputus. Produk sebelumnya tetap ditampilkan.',
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
            );
          }
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  bool isFavorite(String id) {
    return favoriteIds.contains(id);
  }

  void toggleFavorite(String id) {
    if (favoriteIds.contains(id)) {
      favoriteIds.remove(id);
      Get.snackbar('Wishlist', 'Produk dihapus dari wishlist');
    } else {
      favoriteIds.add(id);
      Get.snackbar('Wishlist', 'Produk ditambahkan ke wishlist');
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product, size: 42);
  }

  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product);
  }
}
