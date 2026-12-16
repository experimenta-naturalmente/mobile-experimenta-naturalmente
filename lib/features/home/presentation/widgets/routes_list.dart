import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/data/models/touristic_route.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/network_thumbnail.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_bloc.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_state.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/home_section_title.dart';

class RoutesList extends StatelessWidget {
  const RoutesList({super.key});

  static const double _cardHeight = 96;
  static const double _cardSpacing = 10;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeBloc>().state;
    if (state is! HomeLoaded || state.featuredRoutes.isEmpty) {
      return const SizedBox();
    }
    final routes = state.featuredRoutes.toList();
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.72).clamp(220.0, 360.0).toDouble();
    final rows = routes.length > 1 ? 2 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionTitle('Rotas Turísticas'),
        SizedBox(
          height: _cardHeight * rows + _cardSpacing * (rows - 1),
          child: GridView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: routes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: rows,
              mainAxisExtent: cardWidth,
              mainAxisSpacing: _cardSpacing,
              crossAxisSpacing: _cardSpacing,
            ),
            itemBuilder: (context, index) => _RouteCard(route: routes[index]),
          ),
        ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  final TouristicRoute route;

  const _RouteCard({required this.route});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final stops = route.experienceList;
    final stopNames = stops.map((stop) => stop.title).join(', ');
    final stopsLabel =
        stops.length == 1 ? '1 parada' : '${stops.length} paradas';

    return GestureDetector(
      onTap: () => context
          .read<NavigationCubit>()
          .navigateTo(appPage: AppPage.routes, item: route),
      child: Container(
        decoration: homeCardDecoration(context),
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            NetworkThumbnail(
              url: route.image,
              width: 76,
              height: 76,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    route.name,
                    style: GoogleFonts.josefinSans(
                      textStyle: textTheme.titleMedium,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    stopNames.isNotEmpty ? stopNames : route.description,
                    style: textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    stopsLabel,
                    style: textTheme.labelSmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
