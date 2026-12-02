import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  String rupiah(num value) {
    return 'Rp${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  void _confirmRemoveItem(String id, String name) {
    Get.defaultDialog(
      title: 'Hapus Produk',
      middleText: 'Yakin ingin menghapus $name dari keranjang?',
      textCancel: 'Batal',
      textConfirm: 'Hapus',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.removeItem(id);
        Get.back();
      },
    );
  }

  void _confirmClearCart() {
    Get.defaultDialog(
      title: 'Kosongkan Keranjang',
      middleText: 'Yakin ingin menghapus semua produk dari keranjang?',
      textCancel: 'Batal',
      textConfirm: 'Hapus Semua',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        await controller.clearCart();
        Get.back();
      },
    );
  }

  void _handleDecrease(String id, String name, int quantity) {
    if (quantity <= 1) {
      _confirmRemoveItem(id, name);
    } else {
      controller.decreaseQuantity(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        centerTitle: true,
        actions: [
          Obx(
            () => controller.items.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Kosongkan Keranjang',
                    onPressed: _confirmClearCart,
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 70),
                SizedBox(height: 12),
                Text('Keranjang masih kosong'),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Checkbox(
                  value: controller.isAllSelected,
                  onChanged: (_) => controller.toggleSelectAll(),
                ),
                Expanded(
                  child: Text(
                    'Pilih Semua (${controller.items.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${controller.selectedItemCount} dipilih',
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Divider(),

            ...controller.items.map((item) {
              final isSelected = controller.selectedItemIds.contains(item.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isSelected,
                        onChanged: (_) => controller.toggleSelectItem(item.id),
                      ),
                      Image.network(
                        item.product.imageUrl,
                        width: 75,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.image_not_supported),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('Ukuran: ${item.selectedSize}'),
                            Text(item.product.formattedPrice),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => _handleDecrease(
                                    item.id,
                                    item.product.name,
                                    item.quantity,
                                  ),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  onPressed: () =>
                                      controller.increaseQuantity(item.id),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                            Text(
                              'Subtotal: ${item.formattedSubtotal}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            _confirmRemoveItem(item.id, item.product.name),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),
            const Text(
              'Ringkasan Belanja',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _summaryRow('Subtotal', rupiah(controller.subtotal)),
            _summaryRow('Pajak (11%)', rupiah(controller.tax)),
            _summaryRow('Ongkir', rupiah(controller.shippingFee)),
            const Divider(),
            _summaryRow('Total', rupiah(controller.totalAmount), bold: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: controller.selectedItems.isEmpty
                  ? null
                  : () => Get.toNamed('/checkout'),
              child: Text(
                controller.selectedItems.isEmpty
                    ? 'Pilih Item untuk Checkout'
                    : 'Lanjut ke Checkout (${controller.selectedItemCount})',
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _summaryRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
