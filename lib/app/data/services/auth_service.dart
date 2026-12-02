import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  late final FirebaseAuth _auth;
  StreamSubscription<User?>? _authSubscription;

  final isLoggedIn = false.obs;
  final currentUserEmail = ''.obs;
  final currentUserId = ''.obs;

  String? redirectRoute;

  Future<AuthService> init({FirebaseAuth? auth}) async {
    _auth = auth ?? FirebaseAuth.instance;

    _updateUser(_auth.currentUser);

    _authSubscription = _auth.authStateChanges().listen(_updateUser);

    return this;
  }

  void _updateUser(User? user) {
    isLoggedIn.value = user != null;
    currentUserEmail.value = user?.email ?? '';
    currentUserId.value = user?.uid ?? '';
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
    redirectRoute = null;
  }

  static String mapFirebaseAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'Akun dengan email ini tidak ditemukan.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Kata sandi atau email yang Anda masukkan salah.';
        case 'email-already-in-use':
          return 'Email ini sudah terdaftar. Silakan gunakan email lain atau langsung login.';
        case 'invalid-email':
          return 'Format alamat email tidak valid.';
        case 'weak-password':
          return 'Kata sandi terlalu lemah. Minimal gunakan 6 karakter.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Periksa sambungan data perangkat Anda.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan gagal. Silakan tunggu beberapa saat lagi.';
        case 'operation-not-allowed':
          return 'Metode login Email/Password belum diaktifkan di Firebase Console.';
        default:
          return error.message ??
              'Terjadi kesalahan autentikasi (${error.code}).';
      }
    }

    return error.toString();
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
