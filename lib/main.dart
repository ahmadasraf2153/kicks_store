import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'app/core/middleware/auth_middleware.dart';
import 'app/modules/checkout/bindings/checkout_binding.dart';
import 'app/modules/checkout/views/checkout_view.dart';
import 'app/data/services/auth_service.dart';
import 'app/data/local/storage_service.dart';

import 'app/modules/login/bindings/login_binding.dart';
import 'app/modules/login/views/login_view.dart';
import 'app/modules/register/bindings/register_binding.dart';
import 'app/modules/register/views/register_view.dart';

import 'app/modules/home/bindings/home_binding.dart';
import 'app/modules/home/views/home_view.dart';

import 'app/modules/detail/bindings/detail_binding.dart';
import 'app/modules/detail/views/detail_view.dart';

import 'app/modules/cart/bindings/cart_binding.dart';
import 'app/modules/cart/views/cart_view.dart';

import 'app/modules/wishlist/bindings/wishlist_binding.dart';
import 'app/modules/wishlist/views/wishlist_view.dart';

import 'app/modules/orders/bindings/orders_binding.dart';
import 'app/modules/orders/views/orders_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => AuthService().init());

  runApp(const KicksStoreApp());
}

class KicksStoreApp extends StatelessWidget {
  const KicksStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KicksStore',
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      themeMode: Get.find<StorageService>().themeMode,
      initialRoute: '/',
      getPages: [
        GetPage(
          name: '/',
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: '/checkout',
          page: () => const CheckoutView(),
          binding: CheckoutBinding(),
          middlewares: [AuthMiddleware()],
        ),

        GetPage(
          name: '/orders',
          page: () => const OrdersView(),
          binding: OrdersBinding(),
          middlewares: [AuthMiddleware()],
        ),

        GetPage(
          name: '/detail',
          page: () => const DetailView(),
          binding: DetailBinding(),
        ),
        GetPage(
          name: '/cart',
          page: () => const CartView(),
          binding: CartBinding(),
        ),
        GetPage(
          name: '/wishlist',
          page: () => const WishlistView(),
          binding: WishlistBinding(),
        ),
        GetPage(
          name: '/login',
          page: () => const LoginView(),
          binding: LoginBinding(),
        ),
        GetPage(
          name: '/register',
          page: () => const RegisterView(),
          binding: RegisterBinding(),
        ),
      ],
    );
  }
}
