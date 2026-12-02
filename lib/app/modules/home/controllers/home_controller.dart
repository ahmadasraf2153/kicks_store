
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
  final appliedSearchQuery = ''.obs;
  final sortOption = 'Paling Sesuai'.obs;

  final searchController = TextEditingController();

  late Worker _searchWorker;

  final favoriteIds = <String>{}.obs;
  final products = <ProductModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  CartController get cartController => Get.find<CartController>();

  final categories = ['Semua', 'Running', 'Casual', 'Sport'];

  final sortOptions = [
    'Paling Sesuai',
    'Harga: Terendah ke Tertinggi',
    'Harga: Tertinggi ke Terendah',
    'Rating Tertinggi',
  ];

  List<ProductModel> get filteredProducts {
    final query = appliedSearchQuery.value.toLowerCase().trim();

    final result = products.where((product) {
      final matchesCategory =
          selectedCategory.value == 'Semua' ||
          product.category.toLowerCase() ==
              selectedCategory.value.toLowerCase();

      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();

    switch (sortOption.value) {
      case 'Harga: Terendah ke Tertinggi':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Harga: Tertinggi ke Terendah':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Rating Tertinggi':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return result;
  }

  void searchProducts(String query) {
    searchQuery.value = query;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void selectSort(String option) {
    sortOption.value = option;
  }

  void resetSearchAndFilters() {
    searchController.clear();
    searchQuery.value = '';
    appliedSearchQuery.value = '';
    selectedCategory.value = 'Semua';
    sortOption.value = 'Paling Sesuai';
  }

  @override
  void onInit() {
    super.onInit();

    _searchWorker = debounce(
      searchQuery,
      (query) {
        appliedSearchQuery.value = query;
      },
      time: const Duration(milliseconds: 300),
    );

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

  @override
  void onClose() {
    _searchWorker.dispose();
    searchController.dispose();
    super.onClose();
  }
}

