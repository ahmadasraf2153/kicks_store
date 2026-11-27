import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../local/user_local_datasource.dart';
import '../models/user_model.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  static const String _loginKey = 'is_logged_in';
  static const String _emailKey = 'user_email';

  late SharedPreferences _prefs;

  final UserLocalDataSource _userDataSource = UserLocalDataSource();

  final RxBool isLoggedIn = false.obs;
  final RxString currentUserEmail = ''.obs;

  String? redirectRoute;

  Future<AuthService> init() async {
    _prefs = await SharedPreferences.getInstance();

    final savedLogin = _prefs.getBool(_loginKey) ?? false;
    final savedEmail = _prefs.getString(_emailKey) ?? '';

    if (savedLogin && savedEmail.isNotEmpty) {
      final user = await _userDataSource.findByEmail(savedEmail);

      if (user != null) {
        isLoggedIn.value = true;
        currentUserEmail.value = user.email;
      } else {
        await logout();
      }
    }

    return this;
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt$password')).toString();
  }

  String _generateSalt() {
    final random = Random.secure();

    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final existingUser = await _userDataSource.findByEmail(email);

    if (existingUser != null) return false;

    final salt = _generateSalt();

    final user = UserModel(
      name: name,
      email: email.trim().toLowerCase(),
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
    );

    await _userDataSource.saveUser(user);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final user = await _userDataSource.findByEmail(email);

    if (user == null) return false;

    final inputHash = _hashPassword(password, user.passwordSalt);

    if (inputHash != user.passwordHash) return false;

    isLoggedIn.value = true;
    currentUserEmail.value = user.email;

    await _prefs.setBool(_loginKey, true);
    await _prefs.setString(_emailKey, user.email);

    return true;
  }

  Future<void> logout() async {
    isLoggedIn.value = false;
    currentUserEmail.value = '';
    redirectRoute = null;

    await _prefs.remove(_loginKey);
    await _prefs.remove(_emailKey);
  }
}
