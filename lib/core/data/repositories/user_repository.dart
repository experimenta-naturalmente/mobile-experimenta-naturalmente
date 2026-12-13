import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:http/http.dart' as http;
import 'package:turismo_rural_frontend/core/data/interfaces/i_user_repository.dart';
import 'package:turismo_rural_frontend/core/utils/http_error.dart';
import 'package:turismo_rural_frontend/core/data/models/user.dart';

class UserRepository implements IUserRepository {
  Uri apiUri;

  UserRepository({required this.apiUri});

  @override
  Future<User> getUserById(int userId) async {
    final response = await http.get(
      apiUri.replace(path: 'users/$userId'),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return User.fromJson(jsonData as Map<String, dynamic>);
    } else {
      throw Exception(httpErrorMessage(response, 'Falha ao carregar usuário'));
    }
  }

  @override
  Future<User> loginUser(String username, String password) async {
    try {
      final userCredential = await firebase_auth.FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: username,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('User not found');
      }

      return User(
        id: firebaseUser.uid.hashCode,
        name: firebaseUser.displayName ?? username,
        email: firebaseUser.email ?? '',
        cpf: '',
        phone: '',
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception(_loginErrorMessage(e.code));
    } catch (_) {
      throw Exception(
        'Não foi possível entrar. Verifique os dados e tente novamente.',
      );
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final response = await http.post(
      apiUri.replace(path: 'auth/forgot-password'),
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'email': email.trim()}),
    );
    _ensureOk(response, 'Falha ao solicitar redefinição de senha');
  }

  @override
  Future<void> verifyPasswordResetCode(String email, String code) async {
    final response = await http.post(
      apiUri.replace(path: 'auth/verify-reset-code'),
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'email': email.trim(),
        'code': code.trim(),
      }),
    );
    _ensureOk(response, 'Falha ao validar o código');
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await http.post(
      apiUri.replace(path: 'auth/reset-password'),
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      }),
    );
    _ensureOk(response, 'Falha ao redefinir a senha');
  }

  void _ensureOk(http.Response response, String action) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw Exception(readApiError(response.body) ?? httpErrorMessage(response, action));
  }
}

String _loginErrorMessage(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
    case 'invalid-login-credentials':
      return 'E-mail ou senha incorretos. Verifique os dados e tente novamente.';
    case 'invalid-email':
      return 'Informe um e-mail válido.';
    case 'user-disabled':
      return 'Esta conta foi desativada. Entre em contato com o suporte.';
    case 'too-many-requests':
      return 'Muitas tentativas. Aguarde um pouco e tente novamente.';
    case 'network-request-failed':
      return 'Sem conexão. Verifique a internet e tente novamente.';
    default:
      return 'Não foi possível entrar. Tente novamente.';
  }
}
