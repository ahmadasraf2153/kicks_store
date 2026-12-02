import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/controllers/cart_controller.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/auth_service.dart';

class CheckoutController extends GetxController {
  final cartController = Get.find<CartController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final couponController = TextEditingController();

  final selectedCourier = 'JNE'.obs;
  final selectedPaymentMethod = 'COD'.obs;
  final appliedCoupon = ''.obs;
  final discount = 0.obs;

  bool _isPlacingOrder = false;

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
    if (_isPlacingOrder) return;

    final error = validateForm();

    if (error != null) {
      Get.snackbar('Data Belum Lengkap', error);
      return;
    }

    final selectedItems = cartController.selectedItems.toList();

    if (selectedItems.isEmpty) {
      Get.snackbar('Pilih Produk', 'Pilih minimal satu produk untuk checkout.');
      return;
    }

    final auth = AuthService.to;
    final userId = auth.currentUserId.value;

    if (userId.isEmpty) {
      Get.snackbar('Login Diperlukan', 'Silakan login terlebih dahulu.');
      return;
    }

    _isPlacingOrder = true;

    try {
      final selectedIds = selectedItems.map((item) => item.id).toSet();

      final orderSubtotal = selectedItems.fold<int>(
        0,
        (total, item) => total + item.subtotal,
      );

      final orderTax = (orderSubtotal * 0.11).round();
      final orderShippingFee = shippingFee;
      final orderDiscount = discount.value;
      final orderTotal =
          orderSubtotal + orderTax + orderShippingFee - orderDiscount;

      final orderCourier = selectedCourier.value;
      final orderPaymentMethod = selectedPaymentMethod.value;

      final orderRef = _firestore.collection('orders').doc();

      final orderItems = selectedItems.map((item) {
        return OrderItemModel(
          productId: item.product.id,
          name: item.product.name,
          imageUrl: item.product.imageUrl,
          size: item.selectedSize,
          quantity: item.quantity,
          price: item.product.price,
        );
      }).toList();

      final order = OrderModel(
        id: orderRef.id,
        userId: userId,
        userEmail: auth.currentUserEmail.value,
        recipientName: nameController.text.trim(),
        recipientPhone: phoneController.text.trim(),
        shippingAddress: addressController.text.trim(),
        courier: orderCourier,
        paymentMethod: orderPaymentMethod,
        items: orderItems,
        subtotal: orderSubtotal,
        tax: orderTax,
        shippingFee: orderShippingFee,
        discount: orderDiscount,
        grandTotal: orderTotal,
        status: 'Selesai',
        createdAt: DateTime.now(),
      );

      await _firestore.runTransaction((transaction) async {
        transaction.set(orderRef, order.toMap());
      });

      try {
        await cartController.removeSelectedItemsAsync(itemIds: selectedIds);
      } catch (e) {
        Get.snackbar(
          'Pesanan Tersimpan',
          'Pesanan berhasil dibuat, tetapi keranjang belum berhasil diperbarui.',
        );
        Get.offAllNamed('/orders');
        return;
      }

      Get.snackbar('Pesanan Berhasil', 'Pesanan kamu berhasil disimpan.');

      Get.offAllNamed('/orders');
    } catch (e) {
      Get.snackbar(
        'Gagal Membuat Pesanan',
        'Terjadi kesalahan saat menyimpan pesanan. Keranjang kamu tetap tersimpan.',
      );
    } finally {
      _isPlacingOrder = false;
    }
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
