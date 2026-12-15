import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:turismo_rural_frontend/core/data/interfaces/i_experience_repository.dart';
import 'package:turismo_rural_frontend/core/data/models/event.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/experience_category.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/http_error.dart';
import 'package:turismo_rural_frontend/features/signup/data/experience_registration.dart';

class ExperienceRepository implements IExperienceRepository {
  Uri apiUri;

  ExperienceRepository({required this.apiUri});

  // Upload e cadastro exigem o ID token do Firebase quando REQUIRE_AUTH=true.
  Future<Map<String, String>> _authHeaders() async {
    final token =
        await firebase_auth.FirebaseAuth.instance.currentUser?.getIdToken();
    return token == null ? {} : {'Authorization': 'Bearer $token'};
  }

  @override
  Future<Set<Experience>> fetchExperiencesFromCategory(
    ExperienceCategory category,
  ) async {
    try {
      if (category.name == 'Evento') {
        return fetchEvents();
      }

      final response = await http.get(apiUri.replace(path: 'spot'));
      if (response.statusCode != 200) {
        throw Exception(
          httpErrorMessage(
            response,
            'Falha ao carregar experiências de ${category.name}',
          ),
        );
      }

      final categoriesSet = await fetchExperienceCategories();
      final List<dynamic> spotsJson =
          json.decode(response.body) as List<dynamic>;
      return spotsJson
          .map(
            (json) =>
                Spot.fromJson(json as Map<String, dynamic>, categoriesSet),
          )
          .where(
            (element) => element.category.categoryId == category.categoryId,
          )
          .toSet();
    } on SocketException catch (e) {
      throw Exception('Sem acesso à API ao carregar experiências. $e');
    }
  }

  @override
  Future<Set<ExperienceCategory>> fetchExperienceCategories() async {
    try {
      final response = await http.get(apiUri.replace(path: 'category'));
      if (response.statusCode != 200) {
        throw Exception(
          httpErrorMessage(response, 'Falha ao carregar categorias'),
        );
      }

      final List<dynamic> categoriesJson =
          json.decode(response.body) as List<dynamic>;
      return categoriesJson
          .map(
            (json) => ExperienceCategory.fromJson(json as Map<String, dynamic>),
          )
          .toSet();
    } on SocketException catch (e) {
      throw Exception('Sem acesso à API ao carregar categorias. $e');
    }
  }

  @override
  Future<Spot?> fetchSpotById(int spotId) async {
    final categoriesSet = await fetchExperienceCategories();
    categoriesSet.removeWhere((element) => element.name == 'Evento');

    final response = await http.get(apiUri.replace(path: 'spot/$spotId'));

    if (response.statusCode == 200) {
      final spotJson = json.decode(response.body) as Map<String, dynamic>;
      return Spot.fromJson(spotJson, categoriesSet);
    }
    return null;
  }

  @override
  Future<Event?> fetchEventById(int eventId) async {
    final categoriesSet = await fetchExperienceCategories();
    final categoriesList = categoriesSet;
    categoriesList.removeWhere((element) => element.name != 'Evento');

    final response = await http.get(apiUri.replace(path: 'event/$eventId'));

    if (response.statusCode == 200) {
      final eventJson = json.decode(response.body) as Map<String, dynamic>;
      return Event.fromJson(eventJson, categoriesList.toSet());
    }

    return null;
  }

  @override
  Future<Set<Spot>> fetchAllSpots() async {
    try {
      final categoriesSet = await fetchExperienceCategories();
      categoriesSet.removeWhere((element) => element.name == 'Evento');

      final response = await http.get(apiUri.replace(path: 'spot'));
      if (response.statusCode != 200) {
        throw Exception(httpErrorMessage(response, 'Falha ao carregar spots'));
      }

      final List<dynamic> spotsJson =
          json.decode(response.body) as List<dynamic>;
      return spotsJson
          .map(
            (json) =>
                Spot.fromJson(json as Map<String, dynamic>, categoriesSet),
          )
          .toSet();
    } on SocketException catch (e) {
      throw Exception('Sem acesso à API ao carregar experiências. $e');
    }
  }

  @override
  Future<Set<Spot>> fetchSpotsByProfileId(int profileId) async {
    final response = await http.get(
      apiUri
          .replace(path: 'spot', queryParameters: {'profileId': '$profileId'}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> spotsJson =
          json.decode(response.body) as List<dynamic>;
      final spots = spotsJson
          .map((json) => Spot.fromJsonProfile(json as Map<String, dynamic>))
          .toSet();

      return spots;
    } else if (response.statusCode == 404) {
      return {};
    } else {
      throw Exception(httpErrorMessage(response, 'Falha ao carregar spots'));
    }
  }

  @override
  Future<Set<Event>> fetchEvents() async {
    try {
      final categoriesSet = await fetchExperienceCategories();

      final response = await http.get(apiUri.replace(path: 'event'));
      if (response.statusCode != 200) {
        throw Exception(httpErrorMessage(response, 'Falha ao carregar eventos'));
      }

      final List<dynamic> eventsJson =
          json.decode(response.body) as List<dynamic>;
      return eventsJson
          .map(
            (json) =>
                Event.fromJson(json as Map<String, dynamic>, categoriesSet),
          )
          .toSet();
    } on SocketException catch (e) {
      throw Exception('Sem acesso à API ao carregar eventos. $e');
    }
  }

  @override
  Future<bool> registerExperience(ExperienceRegistration registration) async {
    if (registration.category == null) {
      return false;
    }
    final requestBody = jsonEncode(registration.toJson());

    final response = await http.post(
      registration.category!.name == 'Evento'
          ? apiUri.replace(path: 'event')
          : apiUri.replace(path: 'spot'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        ...await _authHeaders(),
      },
      body: requestBody,
    );

    if (response.statusCode == 201) {
      return true;
    } else {
      throw Exception(
        httpErrorMessage(response, 'Falha ao cadastrar experiência'),
      );
    }
  }

  @override
  Future<String?> uploadImage(
    XFile file,
    Function(int) onProgress,
  ) async {
    final bytes = await file.readAsBytes();
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: file.name),
    });

    final response = await Dio().post(
      apiUri.replace(path: 'upload').toString(),
      data: formData,
      options: Options(headers: await _authHeaders()),
      onSendProgress: (sent, total) {
        if (total > 0) {
          onProgress(((sent / total) * 100).round());
        }
      },
    );

    final data = response.data;
    if (data is Map && data['url'] != null) {
      return data['url'].toString();
    }
    if (data is String && data.isNotEmpty) {
      return data;
    }
    return null;
  }
}
