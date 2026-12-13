import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/data/models/event.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/network_thumbnail.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_bloc.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_state.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/home_section_title.dart';

class EventCarousel extends StatelessWidget {
  const EventCarousel({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeBloc>().state;
    if (state is! HomeLoaded || state.featuredEvents.isEmpty) {
      return const SizedBox();
    }
    final events = state.featuredEvents.toList();
    final screenWidth = MediaQuery.of(context).size.width;
    final eventWidth = (screenWidth * 0.82).clamp(260.0, 480.0).toDouble();
    final eventHeight = eventWidth * 9 / 21;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionTitle('Eventos'),
        SizedBox(
          height: eventHeight + 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _EventCard(
              event: events[index],
              width: eventWidth,
              imageHeight: eventHeight,
            ),
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  final Event event;
  final double width;
  final double imageHeight;

  const _EventCard({
    required this.event,
    required this.width,
    required this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final caption = event.description.isNotEmpty
        ? '${event.name}: ${event.description}'
        : event.name;

    return GestureDetector(
      onTap: () => context
          .read<NavigationCubit>()
          .navigateTo(appPage: AppPage.experiences, item: event),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 1.5,
                ),
              ),
              child: NetworkThumbnail(
                url: event.attachments.firstOrNull?.url,
                width: width,
                height: imageHeight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              caption,
              style: textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
