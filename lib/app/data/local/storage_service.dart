import '../models/user_model.dart';
import '../models/cart_item_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class StorageService extends GetxService {
  static const String _themeKey = 'is_dark_mode';

  late final Box<UserModel> usersBox;

  late final Box<CartItemModel> cartBox;

  late final SharedPreferences _prefs;

  late final Box<ProductModel> productsBox;
  late final Box<ProductModel> wishlistBox;

  final RxBool _isDarkMode = false.obs;

  bool get isDarkMode => _isDarkMode.value;

  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  SharedPreferences get prefs => _prefs;

  Future<StorageService> init({bool initHive = true}) async {
    _prefs = await SharedPreferences.getInstance();

    _isDarkMode.value = _prefs.getBool(_themeKey) ?? false;

    if (initHive) {
      await Hive.initFlutter();
    }

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductModelAdapter());
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CartItemModelAdapter());
    }

    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(UserModelAdapter());
    }

    productsBox = await Hive.openBox<ProductModel>('products_box');
    wishlistBox = await Hive.openBox<ProductModel>('wishlist_box');
    cartBox = await Hive.openBox<CartItemModel>('cart_box');
    usersBox = await Hive.openBox<UserModel>('users_box');

    return this;
  }

  Future<void> toggleTheme() async {
    _isDarkMode.value = !_isDarkMode.value;

    await _prefs.setBool(_themeKey, _isDarkMode.value);

    Get.changeThemeMode(themeMode);

    if (_isDarkMode.value) {
      Get.snackbar(
        'Mode Gelap Diaktifkan',
        'Tampilan hemat daya dan nyaman untuk mata telah aktif.',
        backgroundColor: const Color(0xFF1E293B),
        colorText: Colors.white,
        icon: const Icon(Icons.dark_mode_rounded, color: Colors.amber),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
        borderRadius: 12,
      );
    } else {
      Get.snackbar(
        'Mode Terang Diaktifkan',
        'Tampilan cerah bersemangat telah aktif.',
        backgroundColor: const Color(0xFF4F46E5),
        colorText: Colors.white,
        icon: const Icon(Icons.light_mode_rounded, color: Colors.white),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
        borderRadius: 12,
      );
    }
  }
}
