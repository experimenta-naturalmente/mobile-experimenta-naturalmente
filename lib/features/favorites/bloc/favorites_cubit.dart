import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/core/data/repositories/user_data_repository.dart';

/// IDs das experiências favoritadas pelo usuário logado.
class FavoritesCubit extends Cubit<Set<int>> {
  final UserDataRepository userDataRepository;
  String? _uid;

  FavoritesCubit({required this.userDataRepository}) : super(const {});

  bool get isEnabled => _uid != null;

  Future<void> load(String uid) async {
    _uid = uid;
    try {
      final ids = await userDataRepository.fetchFavoriteIds(uid);
      if (_uid == uid) {
        emit(ids);
      }
    } catch (_) {}
  }

  Future<void> toggle(int experienceId) async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    final previous = state;
    final isFavorite = previous.contains(experienceId);
    emit(
      isFavorite
          ? (Set.of(previous)..remove(experienceId))
          : {...previous, experienceId},
    );
    try {
      if (isFavorite) {
        await userDataRepository.removeFavorite(uid, experienceId);
      } else {
        await userDataRepository.addFavorite(uid, experienceId);
      }
    } catch (_) {
      if (_uid == uid) {
        emit(previous);
      }
    }
  }

  void clear() {
    _uid = null;
    emit(const {});
  }
}
