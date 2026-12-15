import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome_icons.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';

class SpotDetails extends StatelessWidget {
  final Spot spot;

  const SpotDetails({super.key, required this.spot});

  @override
  Widget build(BuildContext context) {
    final hourLabels = groupedOpeningHoursLabels(spot.openingHours);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 6),
                child: const Icon(Icons.access_time_outlined),
              ),
              Text(
                "Horário de atendimento",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final label in hourLabels)
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                ],
              ),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: 10,
                  right: 45,
                ),
                child: Icon(
                  FontAwesome.instagram,
                  size: 40,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 10,
                  right: 10,
                ),
                child: Icon(
                  FontAwesome.facebook,
                  size: 40,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 45,
                  right: 10,
                ),
                child: Icon(
                  FontAwesome.whatsapp,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
