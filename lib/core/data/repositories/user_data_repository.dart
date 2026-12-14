import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';

class UserDataRepository {
  final FirebaseFirestore _firestore;

  UserDataRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  Future<Set<int>> fetchFavoriteIds(String uid) async {
    final doc = await _userDoc(uid).get();
    final favorites = doc.data()?['favoriteExperienceIds'] as List? ?? [];
    return favorites.whereType<num>().map((id) => id.toInt()).toSet();
  }

  Future<void> addFavorite(String uid, int experienceId) {
    return _userDoc(uid).set(
      {
        'favoriteExperienceIds': FieldValue.arrayUnion([experienceId]),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> removeFavorite(String uid, int experienceId) {
    return _userDoc(uid).set(
      {
        'favoriteExperienceIds': FieldValue.arrayRemove([experienceId]),
      },
      SetOptions(merge: true),
    );
  }

  Future<Coordinates?> fetchLastLocation(String uid) async {
    final doc = await _userDoc(uid).get();
    final location = doc.data()?['lastLocation'];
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

  Future<void> saveLastLocation(String uid, Coordinates location) {
    return _userDoc(uid).set(
      {
        'lastLocation': {
          'latitude': location.latitude,
          'longitude': location.longitude,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      },
      SetOptions(merge: true),
    );
  }
}
