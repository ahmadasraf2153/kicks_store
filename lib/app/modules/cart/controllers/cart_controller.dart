import 'package:get/get.dart';

import '../../../data/local/cart_local_datasource.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';

class CartController extends GetxController {
  final items = <CartItemModel>[].obs;
  final selectedItemIds = <String>{}.obs;

  final _cartDataSource = CartLocalDataSource();

  // Semua jumlah produk di keranjang.
  int get totalItemCount =>
      items.fold(0, (total, item) => total + item.quantity);

  // Daftar item yang dipilih.
  List<CartItemModel> get selectedItems =>
      items.where((item) => selectedItemIds.contains(item.id)).toList();

  // Status pilih semua.
  bool get isAllSelected =>
      items.isNotEmpty && selectedItemIds.length == items.length;

  // Total kuantitas item yang dipilih.
  int get selectedItemCount =>
      selectedItems.fold(0, (total, item) => total + item.quantity);

  // Perhitungan hanya berdasarkan item terpilih.
  int get subtotal =>
      selectedItems.fold(0, (total, item) => total + item.subtotal);

  int get tax => (subtotal * 0.11).round();

  int get shippingFee {
    if (selectedItems.isEmpty) return 0;
    return subtotal >= 2000000 ? 0 : 25000;
  }

  int get totalAmount => subtotal + tax + shippingFee;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    final savedItems = await _cartDataSource.getCartItems();

    items.assignAll(savedItems);

    // Item lama otomatis dipilih ketika keranjang dimuat.
    selectedItemIds.assignAll(savedItems.map((item) => item.id));
  }

  Future<void> saveCart() async {
    await _cartDataSource.saveCartItems(items);
  }

  void addItem(ProductModel product, {required int size, int quantity = 1}) {
    final index = items.indexWhere(
      (item) => item.product.id == product.id && item.selectedSize == size,
    );

    late String itemId;

    if (index != -1) {
      itemId = items[index].id;
      items[index].quantity += quantity;
      items.refresh();
    } else {
      final newItem = CartItemModel(
        id: '${product.id}-$size',
        product: product,
        selectedSize: size,
        quantity: quantity,
      );

      itemId = newItem.id;
      items.add(newItem);
    }

    // Produk yang baru ditambahkan otomatis dipilih.
    selectedItemIds.add(itemId);

    saveCart();

    Get.snackbar(
      'Berhasil!',
      '${product.name} ditambahkan ke keranjang.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void toggleSelectItem(String id) {
    if (selectedItemIds.contains(id)) {
      selectedItemIds.remove(id);
    } else if (items.any((item) => item.id == id)) {
      selectedItemIds.add(id);
    }
  }

  void toggleSelectAll() {
    if (isAllSelected) {
      selectedItemIds.clear();
    } else {
      selectedItemIds.assignAll(items.map((item) => item.id));
    }
  }

  void increaseQuantity(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    items[index].quantity++;
    items.refresh();
    saveCart();
  }

  void decreaseQuantity(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    if (items[index].quantity > 1) {
      items[index].quantity--;
      items.refresh();
      saveCart();
    }
  }

  void removeItem(String id) {
    items.removeWhere((item) => item.id == id);
    selectedItemIds.remove(id);
    saveCart();
  }

  Future<void> removeSelectedItemsAsync({Set<String>? itemIds}) async {
    final idsToRemove = itemIds ?? selectedItemIds.toSet();

    if (idsToRemove.isEmpty) return;

    final remainingItems = items
        .where((item) => !idsToRemove.contains(item.id))
        .toList();

    // Simpan ke Hive terlebih dahulu.
    await _cartDataSource.saveCartItems(remainingItems);

    // Perbarui tampilan setelah penyimpanan berhasil.
    items.assignAll(remainingItems);
    selectedItemIds.removeAll(idsToRemove);
  }

  Future<void> clearCart() async {
    items.clear();
    selectedItemIds.clear();
    await _cartDataSource.clearCart();
  }
}
