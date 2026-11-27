import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isPasswordHidden = true.obs;
  final rememberMe = false.obs;
  final isLoading = false.obs;

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email wajib diisi';
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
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

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Kata sandi harus mengandung minimal 1 angka (0-9)';
    }

    return null;
  }

  void togglePassword() {
    isPasswordHidden.toggle();
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final success = await AuthService.to.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!success) {
        Get.snackbar(
          'Login Gagal',
          'Email atau kata sandi salah.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      Get.snackbar(
        'Login Berhasil',
        'Selamat datang di KicksStore!',
        snackPosition: SnackPosition.BOTTOM,
      );

      final returnRoute = AuthService.to.redirectRoute;
      AuthService.to.redirectRoute = null;

      if (returnRoute != null) {
        Get.offNamed(returnRoute);
      } else {
        Get.offAllNamed('/');
      }
    } catch (e) {
      Get.snackbar(
        'Terjadi Kesalahan',
        'Login gagal. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
