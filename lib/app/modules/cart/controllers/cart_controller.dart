import 'package:get/get.dart';

import '../../../data/local/cart_local_datasource.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';

class CartController extends GetxController {
  final items = <CartItemModel>[].obs;
  final _cartDataSource = CartLocalDataSource();

  int get totalItemCount =>
      items.fold(0, (total, item) => total + item.quantity);

  int get subtotal => items.fold(0, (total, item) => total + item.subtotal);

  int get tax => (subtotal * 0.11).round();

  int get shippingFee => subtotal >= 2000000 ? 0 : 25000;

  int get totalAmount => subtotal + tax + shippingFee;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    final savedItems = await _cartDataSource.getCartItems();
    items.assignAll(savedItems);
  }

  Future<void> saveCart() async {
    await _cartDataSource.saveCartItems(items);
  }

  void addItem(ProductModel product, {required int size, int quantity = 1}) {
    final index = items.indexWhere(
      (item) => item.product.id == product.id && item.selectedSize == size,
    );

    if (index != -1) {
      items[index].quantity += quantity;
      items.refresh();
    } else {
      items.add(
        CartItemModel(
          id: '${product.id}-$size',
          product: product,
          selectedSize: size,
          quantity: quantity,
        ),
      );
    }

    saveCart();

    Get.snackbar(
      'Berhasil!',
      '${product.name} ditambahkan ke keranjang.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void increaseQuantity(String id) {
    final item = items.firstWhere((item) => item.id == id);
    item.quantity++;
    items.refresh();
    saveCart();
  }

  void decreaseQuantity(String id) {
    final item = items.firstWhere((item) => item.id == id);

    if (item.quantity > 1) {
      item.quantity--;
      items.refresh();
      saveCart();
    }
  }

  void removeItem(String id) {
    items.removeWhere((item) => item.id == id);
    saveCart();
  }

  Future<void> clearCart() async {
    items.clear();
    await _cartDataSource.clearCart();
  }
}
