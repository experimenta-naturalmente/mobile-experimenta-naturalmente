import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:http/http.dart' as http;
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';
import 'package:turismo_rural_frontend/core/utils/http_error.dart';

class UserProfileData {
  final String name;
  final String email;
  final String cpf;
  final String phone;

  const UserProfileData({
    required this.name,
    required this.email,
    required this.cpf,
    required this.phone,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      cpf: json['cpf']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }
}

/// Dados do usuário logado guardados na API (rotas /me), autenticados com o
/// ID token do Firebase Auth.
class UserDataRepository {
  final Uri apiUri;

  UserDataRepository({required this.apiUri});

  Uri _uri(String path) => apiUri.replace(path: path);

  Future<Map<String, String>> _headers({String? contentType}) async {
    final user = firebase_auth.FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Usuário não autenticado.');
    }
    final token = await user.getIdToken();
    return {
      'Authorization': 'Bearer $token',
      if (contentType != null) 'Content-Type': contentType,
    };
  }

  void _ensureOk(http.Response response, String action) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw Exception(httpErrorMessage(response, action));
  }

  Future<UserProfileData> fetchProfile() async {
    final response = await http.get(_uri('me'), headers: await _headers());
    _ensureOk(response, 'Falha ao carregar o perfil');
    return UserProfileData.fromJson(
      json.decode(response.body) as Map<String, dynamic>,
    );
  }

  /// Campos nulos não são alterados.
  Future<void> saveProfile({
    String? name,
    String? email,
    String? cpf,
    String? phone,
  }) async {
    final response = await http.put(
      _uri('me'),
      headers: await _headers(contentType: 'application/json; charset=UTF-8'),
      body: jsonEncode({
        if (name != null) 'name': name,
        if (email != null) 'email': email,
        if (cpf != null) 'cpf': cpf,
        if (phone != null) 'phone': phone,
      }),
    );
    _ensureOk(response, 'Falha ao salvar o perfil');
  }

  Future<Uint8List?> fetchProfileImage() async {
    final response = await http.get(
      _uri('me/profile-image'),
      headers: await _headers(),
    );
    if (response.statusCode == 404) {
      return null;
    }
    _ensureOk(response, 'Falha ao carregar a foto de perfil');
    return response.bodyBytes;
  }

  Future<void> uploadProfileImage(Uint8List jpegBytes) async {
    final response = await http.put(
      _uri('me/profile-image'),
      headers: await _headers(contentType: 'image/jpeg'),
      body: jpegBytes,
    );
    _ensureOk(response, 'Falha ao atualizar a foto de perfil');
  }

  Future<Set<int>> fetchFavoriteIds() async {
    final response = await http.get(
      _uri('me/favorites'),
      headers: await _headers(),
    );
    _ensureOk(response, 'Falha ao carregar favoritos');
    final favorites = json.decode(response.body) as List? ?? [];
    return favorites.whereType<num>().map((id) => id.toInt()).toSet();
  }

  Future<void> addFavorite(int experienceId) async {
    final response = await http.put(
      _uri('me/favorites/$experienceId'),
      headers: await _headers(),
    );
    _ensureOk(response, 'Falha ao favoritar');
  }

  Future<void> removeFavorite(int experienceId) async {
    final response = await http.delete(
      _uri('me/favorites/$experienceId'),
      headers: await _headers(),
    );
    _ensureOk(response, 'Falha ao remover favorito');
  }

  Future<Coordinates?> fetchLastLocation() async {
    final response = await http.get(
      _uri('me/location'),
      headers: await _headers(),
    );
    if (response.statusCode == 204) {
      return null;
    }
    _ensureOk(response, 'Falha ao carregar a localização');
    final location = json.decode(response.body);
    if (location is! Map) {
      return null;
    }
    final latitude = location['latitude'];
    final longitude = location['longitude'];
    if (latitude is! num || longitude is! num) {
      return null;
    }
    return Coordinates(latitude.toDouble(), longitude.toDouble());
  }

  Future<void> saveLastLocation(Coordinates location) async {
    final response = await http.put(
      _uri('me/location'),
      headers: await _headers(contentType: 'application/json; charset=UTF-8'),
      body: jsonEncode({
        'latitude': location.latitude,
        'longitude': location.longitude,
      }),
    );
    _ensureOk(response, 'Falha ao salvar a localização');
  }
}
