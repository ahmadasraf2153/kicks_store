import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';
import '../../login/controllers/login_controller.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  final isLoading = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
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

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi';
    }
    if (value != passwordController.text) {
      return 'Kata sandi tidak sama';
    }
    return null;
  }

  void togglePassword() {
    isPasswordHidden.toggle();
  }

  void toggleConfirmPassword() {
    isConfirmPasswordHidden.toggle();
  }

  Future<void> register() async {
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      final registeredName = nameController.text.trim();
      final registeredEmail = emailController.text.trim();

      if (!Get.isRegistered<AuthService>()) {
        throw StateError('AuthService belum diinisialisasi.');
      }

      await AuthService.to.register(registeredEmail, passwordController.text);

      String? returnRoute = AuthService.to.redirectRoute;
      AuthService.to.redirectRoute = null;

      if (returnRoute != null && returnRoute.isNotEmpty) {
        Get.until(
          (route) =>
              route.isFirst ||
              (route.settings.name != '/login' &&
                  route.settings.name != '/register'),
        );

        Get.toNamed(returnRoute);

        if (!Get.testMode && Get.overlayContext != null) {
          Get.snackbar(
            'Pendaftaran Berhasil 🎉',
            'Akun untuk $registeredName berhasil dibuat! Melanjutkan ke proses pemesanan...',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 4),
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
          );
        }
      } else {
        if (Get.isRegistered<AuthService>()) {
          await AuthService.to.logout();
        }

        if (Get.isRegistered<LoginController>()) {
          Get.find<LoginController>().emailController.text = registeredEmail;
        }

        if (Get.context != null && Navigator.canPop(Get.context!)) {
          Get.back();
        } else {
          Get.offNamed('/login');
        }

        if (!Get.testMode && Get.overlayContext != null) {
          Get.snackbar(
            'Pendaftaran Berhasil 🎉',
            'Akun untuk $registeredName berhasil dibuat! Silakan masuk dengan kata sandi Anda.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 4),
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
          );
        }
      }
    } catch (e) {
      if (!Get.testMode && Get.overlayContext != null) {
        Get.snackbar(
          'Gagal Mendaftar',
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
