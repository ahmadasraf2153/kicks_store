import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kicks_store/app/data/services/auth_service.dart';
import 'package:kicks_store/app/data/local/storage_service.dart';
import 'package:kicks_store/app/modules/home/controllers/home_controller.dart';
import 'package:kicks_store/app/modules/home/views/components/product_card.dart';
import 'package:kicks_store/app/modules/home/widgets/product_card_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  void _openAccount(BuildContext context) {
    if (AuthService.to.isLoggedIn.value) {
      _showAccountBottomSheet(context);
    } else {
      Get.toNamed('/login');
    }
  }

  void _showAccountBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Obx(() {
          final email = AuthService.to.currentUserEmail.value;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 24),

                const CircleAvatar(
                  radius: 35,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Akun Saya',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                Text(
                  email,
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: Colors.green, size: 17),
                      SizedBox(width: 6),
                      Text(
                        'Terautentikasi Firebase',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('Wishlist Saya'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Get.back();
                    Get.toNamed('/wishlist');
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined),
                  title: const Text('Keranjang Belanja'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Get.back();
                    Get.toNamed('/cart');
                  },
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Get.back();
                      _confirmLogout();
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar dari Akun'),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          );
        });
      },
    );
  }

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun KicksStore?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Get.back();
              await AuthService.to.logout();
              Get.offAllNamed('/login');

              Get.snackbar(
                'Berhasil Logout',
                'Anda telah keluar dari akun.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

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
          Obx(() {
            final loggedIn = AuthService.to.isLoggedIn.value;

            return IconButton(
              onPressed: () => _openAccount(context),
              icon: Icon(
                loggedIn ? Icons.account_circle : Icons.person_outline,
              ),
              tooltip: 'Akun Saya',
            );
          }),
          IconButton(
            onPressed: () => Get.toNamed('/orders'),
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Riwayat Pesanan',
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
        final loggedIn = AuthService.to.isLoggedIn.value;
        final email = AuthService.to.currentUserEmail.value;
        final displayName = email.isNotEmpty
            ? email.split('@').first
            : 'Sneakers Enthusiast';

        return RefreshIndicator(
          onRefresh: controller.fetchProducts,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                loggedIn
                    ? 'Halo, $displayName! 👋'
                    : 'Halo, Sneakers Enthusiast! 👋',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Temukan Sepatu Favoritmu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextField(
                onChanged: controller.searchProducts,
                decoration: InputDecoration(
                  hintText: 'Cari sepatu favoritmu...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF06292), Color(0xFFC2185B)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SPECIAL PROMO',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Diskon Rp25.000',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Gunakan kode KICKS10 saat checkout!',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.local_offer,
                      color: Colors.white,
                      size: 55,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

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
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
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
