import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';
import 'package:turismo_rural_frontend/core/data/repositories/user_data_repository.dart';
import 'package:turismo_rural_frontend/core/services/location/location_service.dart';

/// Última localização conhecida do usuário logado; `null` quando deslogado
/// ou sem localização.
class UserLocationCubit extends Cubit<Coordinates?> {
  final UserDataRepository userDataRepository;
  final LocationService locationService;
  String? _uid;

  UserLocationCubit({
    required this.userDataRepository,
    required this.locationService,
  }) : super(null);

  Future<void> load(String uid) async {
    _uid = uid;
    try {
      final lastLocation = await userDataRepository.fetchLastLocation(uid);
      if (_uid == uid && lastLocation != null && state == null) {
        emit(lastLocation);
      }
    } catch (_) {}
    await refresh();
  }

  Future<void> refresh() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    final location = await locationService.getCurrentLocation();
    if (location == null || _uid != uid) {
      return;
    }
    emit(location);
    try {
      await userDataRepository.saveLastLocation(uid, location);
    } catch (_) {}
  }

  void clear() {
    _uid = null;
    emit(null);
  }
}
