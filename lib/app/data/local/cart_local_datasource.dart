import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/cart_item_model.dart';

class CartLocalDataSource {
  static const String _boxName = 'cart_box';

  Future<Box<CartItemModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<CartItemModel>(_boxName);
    }

    return await Hive.openBox<CartItemModel>(_boxName);
  }

  Future<List<CartItemModel>> getCartItems() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> saveCartItems(List<CartItemModel> items) async {
    final box = await _box;
    await box.clear();

    for (final item in items) {
      await box.put(item.id, item);
    }
  }

  Future<void> clearCart() async {
    final box = await _box;
    await box.clear();
  }
}
