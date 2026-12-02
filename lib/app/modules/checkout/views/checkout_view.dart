import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/checkout_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  String rupiah(num value) {
    return 'Rp${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout'), centerTitle: true),
      body: Obx(() {
        final selectedItems = cart.selectedItems;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Data Penerima',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp',
                hintText: '08xxxxxxxxxx',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller.addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap',
                border: OutlineInputBorder(),
              ),
            ),

            const Divider(height: 32),

            const Text(
              'Pilihan Kurir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            RadioGroup<String>(
              groupValue: controller.selectedCourier.value,
              onChanged: (value) {
                if (value != null) {
                  controller.selectedCourier.value = value;
                }
              },
              child: Column(
                children: controller.courierFees.entries
                    .map(
                      (courier) => RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(courier.key),
                        subtitle: Text(rupiah(courier.value)),
                        value: courier.key,
                      ),
                    )
                    .toList(),
              ),
            ),

            const Divider(height: 32),

            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            RadioGroup<String>(
              groupValue: controller.selectedPaymentMethod.value,
              onChanged: (value) {
                if (value != null) {
                  controller.selectedPaymentMethod.value = value;
                }
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('COD (Bayar di Tempat)'),
                    value: 'COD',
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Transfer Bank'),
                    value: 'Transfer Bank',
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('QRIS'),
                    value: 'QRIS',
                  ),
                ],
              ),
            ),

            const Divider(height: 32),

            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (selectedItems.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('Belum ada produk yang dipilih.')),
              )
            else
              ...selectedItems.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.product.name),
                  subtitle: Text(
                    'Ukuran ${item.selectedSize} • ${item.quantity} barang',
                  ),
                  trailing: Text(item.formattedSubtotal),
                ),
              ),

            const Divider(height: 28),

            const Text(
              'Kode Kupon',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.couponController,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan kode kupon',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: controller.applyCoupon,
                  child: const Text('Pakai'),
                ),
              ],
            ),

            if (controller.appliedCoupon.value.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Kupon ${controller.appliedCoupon.value}'),
                subtitle: const Text('Diskon Rp25.000'),
                trailing: IconButton(
                  onPressed: controller.removeCoupon,
                  icon: const Icon(Icons.close),
                ),
              ),

            const Divider(height: 28),

            _summaryRow('Subtotal', rupiah(cart.subtotal)),
            _summaryRow('Pajak (11%)', rupiah(cart.tax)),
            _summaryRow('Ongkir', rupiah(controller.shippingFee)),
            _summaryRow('Diskon', rupiah(controller.discount.value)),

            const Divider(),

            _summaryRow(
              'Total Pembayaran',
              rupiah(controller.totalPayment),
              bold: true,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedItems.isEmpty ? null : controller.placeOrder,
                child: const Text('Buat Pesanan'),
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
