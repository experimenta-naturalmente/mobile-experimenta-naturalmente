import 'dart:math';

import 'package:equatable/equatable.dart';

class Coordinates extends Equatable {
  static const double _earthRadiusKm = 6371;

  final double latitude;
  final double longitude;

  const Coordinates(this.latitude, this.longitude);

  double distanceInKmTo(Coordinates other) {
    final dLat = _toRadians(other.latitude - latitude);
    final dLng = _toRadians(other.longitude - longitude);
    final a = pow(sin(dLat / 2), 2) +
        cos(_toRadians(latitude)) *
            cos(_toRadians(other.latitude)) *
            pow(sin(dLng / 2), 2);
    return 2 * _earthRadiusKm * asin(sqrt(a));
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  @override
  List<Object?> get props => [latitude, longitude];
}
