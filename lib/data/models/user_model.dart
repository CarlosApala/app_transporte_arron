



import 'package:app_transporte/domain/entities/user_entities.dart';

class UserModel extends UserEntity {
  const UserModel({
    required String id,
    required String email,
  }) : super(id: id, email: email);

  factory UserModel.fromSupabase(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'],
      email: data['email'],
    );
  }
}
