import 'package:kicks_store/app/data/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kicks_store/app/modules/home/controllers/home_controller.dart';
import 'package:kicks_store/app/modules/home/views/components/product_card.dart';
import 'package:kicks_store/app/data/local/storage_service.dart';
import 'package:kicks_store/app/modules/home/widgets/product_card_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'KicksStore',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await AuthService.to.logout();
              Get.offAllNamed('/login');
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
          IconButton(
            onPressed: () => Get.toNamed('/wishlist'),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            onPressed: () => Get.toNamed('/cart'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            onPressed: () => Get.find<StorageService>().toggleTheme(),
            icon: Icon(Get.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Ganti Tema',
          ),
        ],
      ),
      body: Obx(() {
        return RefreshIndicator(
          onRefresh: controller.fetchProducts,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Temukan Sepatu Favoritmu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              const Text(
                'Kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    final selected =
                        controller.selectedCategory.value == category;

                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => controller.selectCategory(category),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Shoes',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text('${controller.filteredProducts.length} produk'),
                ],
              ),

              const SizedBox(height: 16),

              if (controller.isLoading.value && controller.products.isEmpty)
                const ProductGridShimmer(itemCount: 4)
              else if (controller.products.isEmpty)
                Column(
                  children: [
                    const SizedBox(height: 30),
                    const Icon(Icons.cloud_off, size: 50, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage.value.isEmpty
                          ? 'Belum ada produk'
                          : controller.errorMessage.value,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: controller.fetchProducts,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                )
              else if (controller.filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Tidak ada produk di kategori ini.'),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) {
                    final product = controller.filteredProducts[index];

                    return ProductCard(
                      product: product,
                      isFavorite: controller.isFavorite(product.id),
                      onToggleFavorite: () =>
                          controller.toggleFavorite(product.id),
                      onAddToCart: () => controller.addToCart(product),
                      onTap: () => controller.openDetail(product),
                    );
                  },
                ),

              if (controller.isLoading.value && controller.products.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      }),
    );
  }
}
