import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';

class LoginController extends GetxController {
  @override
  void onInit() {
    super.onInit();

    if (Get.isRegistered<AuthService>() && AuthService.to.isLoggedIn.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed('/');
      });
    }
  }

  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isPasswordHidden = true.obs;
  final rememberMe = true.obs;
  final isLoading = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }

    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }

    return null;
  }

  void togglePassword() {
    isPasswordHidden.toggle();
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  Future<void> login() async {
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      if (!Get.isRegistered<AuthService>()) {
        throw StateError('AuthService belum diinisialisasi.');
      }

      await AuthService.to.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!Get.testMode && Get.overlayContext != null) {
        Get.snackbar(
          'Berhasil Masuk 🎉',
          'Selamat datang kembali di KicksStore!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
          icon: const Icon(Icons.check_circle_outline, color: Colors.white),
        );
      }

      String? returnRoute = AuthService.to.redirectRoute;
      AuthService.to.redirectRoute = null;

      if (returnRoute != null && returnRoute.isNotEmpty) {
        Get.offNamed(returnRoute);
      } else {
        Get.offAllNamed('/');
      }
    } catch (e) {
      if (!Get.testMode && Get.overlayContext != null) {
        Get.snackbar(
          'Gagal Masuk',
          AuthService.mapFirebaseAuthError(e),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
