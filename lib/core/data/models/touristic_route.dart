import 'package:turismo_rural_frontend/core/data/models/route_item.dart';
import 'package:turismo_rural_frontend/core/utils/common.dart';

class TouristicRoute {
  final int routeId;
  final String name;
  final String description;
  final String? coverImage;
  final List<RouteItem> experienceList;

  TouristicRoute({
    required this.routeId,
    required this.name,
    required this.description,
    required this.experienceList,
    this.coverImage,
  });

  /// Capa cadastrada no painel; sem ela, a imagem da primeira parada.
  String? get image => coverImage ?? experienceList.firstOrNull?.image;

  factory TouristicRoute.fromJson(Map<String, dynamic> json) {
    final experienceJsonList = json['experiences'] as List? ?? [];

    final experienceList = experienceJsonList
        .map((json) => RouteItem.fromJson(json as Map<String, dynamic>))
        .toList();

    final coverImage = json['coverImage'] as String?;

    return TouristicRoute(
      routeId: json['id'] as int,
      name: decodeUtf8(json['name'] as String),
      description: decodeUtf8(json['description'] as String),
      coverImage: coverImage == null || coverImage.isEmpty ? null : coverImage,
      experienceList: experienceList,
    );
  }

  List<Object?> get props => [
        routeId,
        name,
        description,
        coverImage,
        experienceList,
      ];
}
