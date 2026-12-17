import 'package:flutter/material.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/details_section.dart';

class SpotDetails extends StatelessWidget {
  final Spot spot;

  const SpotDetails({super.key, required this.spot});

  @override
  Widget build(BuildContext context) {
    final hourLabels = dailyOpeningHoursLabels(spot.openingHours);
    final bodyStyle = detailsBodyStyle(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: DetailsSectionTitle(
            icon: Icons.history,
            title: 'Horário de Atendimento',
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hourLabels.isEmpty)
                  Text('Horário não informado', style: bodyStyle)
                else
                  for (final label in hourLabels) Text(label, style: bodyStyle),
              ],
            ),
          ),
        ),
        const ExperienceSocialLinks(),
        const SizedBox(height: 60),
      ],
    );
  }
}
