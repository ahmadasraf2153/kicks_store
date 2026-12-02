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
  final searchQuery = ''.obs;
  final favoriteIds = <String>{}.obs;
  final products = <ProductModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  CartController get cartController => Get.find<CartController>();

  final categories = ['Semua', 'Running', 'Casual', 'Sport'];

  List<ProductModel> get filteredProducts {
    return products.where((product) {
      final matchesCategory =
          selectedCategory.value == 'Semua' ||
          product.category.toLowerCase() ==
              selectedCategory.value.toLowerCase();

      final matchesSearch = product.name.toLowerCase().contains(
        searchQuery.value.toLowerCase(),
      );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void searchProducts(String query) {
    searchQuery.value = query;
  }

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    fetchProducts();
  }

  void loadFavorites() {
    final wishlist = repository.getWishlist();
    favoriteIds.assignAll(wishlist.map((product) => product.id).toSet());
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
            'Berhasil memuat ${remoteProducts.length} produk!',
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
          );

        case Failure(error: final error):
          errorMessage.value = error;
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

  Future<void> toggleFavorite(String id) async {
    final product = products.firstWhereOrNull((item) => item.id == id);

    if (product == null) return;

    await repository.toggleWishlist(product);

    if (repository.isFavorite(id)) {
      favoriteIds.add(id);
      Get.snackbar('Wishlist', 'Produk ditambahkan ke wishlist');
    } else {
      favoriteIds.remove(id);
      Get.snackbar('Wishlist', 'Produk dihapus dari wishlist');
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product, size: 42);
  }

  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product);
  }
}
