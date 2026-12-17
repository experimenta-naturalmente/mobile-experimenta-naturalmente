import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:turismo_rural_frontend/core/data/models/event.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/details_section.dart';

class EventDetails extends StatelessWidget {
  final Event event;

  const EventDetails({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final bodyStyle = detailsBodyStyle(context);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: DetailsSectionTitle(
            icon: Icons.history,
            title: 'Horários do Evento',
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Início: ${dateFormat.format(DateTime.parse(event.eventStart))}",
                  style: bodyStyle,
                ),
                Text(
                  "Fim: ${dateFormat.format(DateTime.parse(event.eventEnd))}",
                  style: bodyStyle,
                ),
                const SizedBox(height: 20),
                const DetailsSectionTitle(
                  icon: Icons.info_outline,
                  title: 'Detalhes',
                ),
                const SizedBox(height: 8),
                Text(event.details, style: bodyStyle),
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
