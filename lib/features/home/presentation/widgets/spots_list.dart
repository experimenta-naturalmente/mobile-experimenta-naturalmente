import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/common.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/network_thumbnail.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_bloc.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_state.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/home_section_title.dart';

class SpotsList extends StatelessWidget {
  const SpotsList({super.key});

  static const double _cardHeight = 60;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeBloc>().state;
    if (state is! HomeLoaded || state.featuredSpots.isEmpty) {
      return const SizedBox();
    }
    final categories = state.spotCategories.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionTitle('Experiências'),
        for (final category in categories)
          _buildCategoryGroup(
            pluralCategoryName(category),
            state.featuredSpots
                .where(
                    (spot) => spot.category.categoryId == category.categoryId)
                .toList(),
          ),
      ],
    );
  }

  Widget _buildCategoryGroup(String title, List<Spot> spots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(title, subtitle: true),
        SizedBox(
          height: _cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: spots.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => _SpotCard(spot: spots[index]),
          ),
        ),
      ],
    );
  }
}

class _SpotCard extends StatelessWidget {
  final Spot spot;

  const _SpotCard({required this.spot});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context
          .read<NavigationCubit>()
          .navigateTo(appPage: AppPage.experiences, item: spot),
      child: Container(
        decoration: homeCardDecoration(context),
        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
        constraints: const BoxConstraints(maxWidth: 240),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NetworkThumbnail(
              url: spot.attachments.firstOrNull?.url,
              width: 46,
              height: 46,
              borderRadius: BorderRadius.circular(23),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                spot.name,
                style: Theme.of(context).textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
