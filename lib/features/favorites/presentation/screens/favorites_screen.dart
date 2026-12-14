import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/repositories/experience_repository.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/backgrounds/double_circle.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/empty_list.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/loading_indicator.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_list_item.dart';
import 'package:turismo_rural_frontend/features/favorites/bloc/favorites_cubit.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final Future<List<Experience>> _experiences = _loadExperiences();

  Future<List<Experience>> _loadExperiences() async {
    final repository = context.read<ExperienceRepository>();
    final results = await Future.wait([
      repository.fetchAllSpots(),
      repository.fetchEvents(),
    ]);
    return [...results[0], ...results[1]];
  }

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.watch<FavoritesCubit>().state;
    return SafeArea(
      child: Stack(
        children: [
          DoubleCircle(),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Favoritos',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Experience>>(
                  future: _experiences,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const LoadingIndicator();
                    }
                    if (snapshot.hasError) {
                      return const Center(
                        child: EmptyList(
                          message: 'Não foi possível carregar os favoritos',
                        ),
                      );
                    }
                    final favorites = snapshot.data!
                        .where((e) => favoriteIds.contains(e.id))
                        .toList();
                    if (favorites.isEmpty) {
                      return const Center(
                        child: EmptyList(message: 'Nenhum favorito'),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(left: 8, bottom: 8),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final experience = favorites[index];
                        return ExperienceListItem(
                          experience: experience,
                          onTap: () =>
                              context.read<NavigationCubit>().navigateTo(
                                    appPage: AppPage.experiences,
                                    item: experience,
                                  ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
