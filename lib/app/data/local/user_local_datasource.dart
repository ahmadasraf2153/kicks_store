import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/user_model.dart';

class UserLocalDataSource {
  static const String _boxName = 'users_box';

  Future<Box<UserModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<UserModel>(_boxName);
    }

    return await Hive.openBox<UserModel>(_boxName);
  }

  Future<UserModel?> findByEmail(String email) async {
    final box = await _box;

    try {
      return box.values.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) async {
    final box = await _box;
    await box.put(user.email.toLowerCase(), user);
  }
}
