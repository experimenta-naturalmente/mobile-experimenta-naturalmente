import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/services/location/user_location_cubit.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_bloc.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_state.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_widget.dart';
import 'package:turismo_rural_frontend/features/favorites/bloc/favorites_cubit.dart';

/// [ExperienceWidget] com distância e favorito do usuário logado.
class ExperienceListItem extends StatelessWidget {
  final Experience experience;
  final VoidCallback onTap;

  const ExperienceListItem({
    super.key,
    required this.experience,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<LoginBloc>().state is ProfileState;
    final userLocation = context.watch<UserLocationCubit>().state;
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.state.contains(experience.id),
    );
    final Coordinates? experienceLocation = experience.coordinates;

    return ExperienceWidget(
      experience: experience,
      onTap: onTap,
      distanceKm: isLoggedIn && userLocation != null && experienceLocation != null
          ? userLocation.distanceInKmTo(experienceLocation)
          : null,
      isFavorite: isFavorite,
      onFavoritePressed: isLoggedIn
          ? () => context.read<FavoritesCubit>().toggle(experience.id)
          : null,
    );
  }
}
