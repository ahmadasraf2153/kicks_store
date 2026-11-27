import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  final cartController = Get.find<CartController>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final couponController = TextEditingController();

  final selectedCourier = 'JNE'.obs;
  final appliedCoupon = ''.obs;
  final discount = 0.obs;

  final Map<String, int> courierFees = {
    'JNE': 25000,
    'SiCepat': 22000,
    'GoSend Instant': 35000,
  };

  int get shippingFee => courierFees[selectedCourier.value] ?? 25000;

  int get totalPayment =>
      cartController.subtotal +
      cartController.tax +
      shippingFee -
      discount.value;

  void applyCoupon() {
    final code = couponController.text.trim().toUpperCase();

    if (code == 'SMKBISA' || code == 'KICKS10') {
      appliedCoupon.value = code;
      discount.value = 25000;
      Get.snackbar('Kupon Berhasil', 'Diskon Rp25.000 berhasil diterapkan.');
    } else {
      appliedCoupon.value = '';
      discount.value = 0;
      Get.snackbar('Kupon Tidak Valid', 'Periksa kembali kode kupon.');
    }
  }

  void removeCoupon() {
    appliedCoupon.value = '';
    discount.value = 0;
    couponController.clear();
  }

  String? validateForm() {
    if (nameController.text.trim().isEmpty) {
      return 'Nama penerima wajib diisi.';
    }

    if (!RegExp(r'^08[0-9]{8,11}$').hasMatch(phoneController.text.trim())) {
      return 'Nomor WhatsApp harus diawali 08 dan berisi 10–13 angka.';
    }

    if (addressController.text.trim().isEmpty) {
      return 'Alamat lengkap wajib diisi.';
    }

    return null;
  }

  Future<void> placeOrder() async {
    final error = validateForm();

    if (error != null) {
      Get.snackbar('Data Belum Lengkap', error);
      return;
    }

    if (cartController.items.isEmpty) {
      Get.snackbar('Keranjang Kosong', 'Tambahkan produk terlebih dahulu.');
      return;
    }

    Get.dialog(
      AlertDialog(
        title: const Text('Pesanan Berhasil!'),
        content: Text(
          'Terima kasih ${nameController.text.trim()}.\n'
          'Pesanan kamu berhasil dibuat dengan total '
          'Rp${totalPayment.toString()}.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await cartController.clearCart();
              Get.back();
              Get.offAllNamed('/');
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    couponController.dispose();
    super.onClose();
  }
}
