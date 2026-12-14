import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';

class ExperienceWidget extends StatelessWidget {
  final Experience experience;
  final Function() onTap;
  final double? distanceKm;
  final bool isFavorite;

  /// Quando `null`, o botão de favoritar não é exibido.
  final VoidCallback? onFavoritePressed;

  const ExperienceWidget({
    super.key,
    required this.experience,
    required this.onTap,
    this.distanceKm,
    this.isFavorite = false,
    this.onFavoritePressed,
  });

  static final _ratingFormat = NumberFormat('0.0', 'pt_BR');
  static final _distanceFormat = NumberFormat('0.#', 'pt_BR');

  String _formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).round()}m';
    }
    return '${_distanceFormat.format(km)}km';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final experience = this.experience;
    final rating = experience.rating;
    final hoursLabel = experience is Spot
        ? todayOpeningHoursLabel(experience.openingHours, DateTime.now())
        : null;
    final hasDetails = rating != null || hoursLabel != null;

    return ListTile(
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: experience.name),
            if (distanceKm != null)
              TextSpan(
                text: '  •  ${_formatDistance(distanceKm!)}',
                style: secondaryStyle,
              ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: hasDetails
          ? Text.rich(
              TextSpan(
                style: secondaryStyle,
                children: [
                  if (rating != null) ...[
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.star,
                        size: 18,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    TextSpan(
                      text: ' ${_ratingFormat.format(rating)}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (rating != null && hoursLabel != null)
                    const TextSpan(text: '  •  '),
                  if (hoursLabel != null) TextSpan(text: hoursLabel),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : Text(
              experience.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      onTap: onTap,
      trailing: onFavoritePressed == null
          ? null
          : IconButton(
              onPressed: onFavoritePressed,
              tooltip: isFavorite ? 'Remover dos favoritos' : 'Favoritar',
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
            ),
      leading: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(),
        ),
        child: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.transparent,
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: experience.attachments.firstOrNull?.url ??
                  'https://picsum.photos/200/300?random=${experience.id}',
              fit: BoxFit.cover,
              width: 48,
              height: 48,
              placeholder: (context, url) => const CircularProgressIndicator(),
              errorWidget: (context, url, error) => Image.network(
                experience.attachments.firstOrNull?.url ??
                    'https://picsum.photos/200/300?random=${experience.id}',
                fit: BoxFit.cover,
                width: 48,
                height: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
