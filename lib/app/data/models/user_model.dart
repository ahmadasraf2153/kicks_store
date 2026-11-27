
import 'package:hive_ce/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 2)
class UserModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String email;

  @HiveField(2)
  String passwordHash;

  @HiveField(3)
  String passwordSalt;

  UserModel({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
  });
}

