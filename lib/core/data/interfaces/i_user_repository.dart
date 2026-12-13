import 'package:turismo_rural_frontend/core/data/models/user.dart';

abstract class IUserRepository<TUser> {
  Future<User> getUserById(int userId);
  Future<User> loginUser(String username, String password);
  Future<void> requestPasswordReset(String email);
  Future<void> verifyPasswordResetCode(String email, String code);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}
