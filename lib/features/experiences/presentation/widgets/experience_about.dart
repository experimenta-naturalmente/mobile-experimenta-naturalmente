import 'package:flutter/material.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';

class ExperienceAbout extends StatelessWidget {
  final Experience experience;

  const ExperienceAbout({super.key, required this.experience});

  @override
  Widget build(BuildContext context) {
    final experience = this.experience;
    final hoursLabel = experience is Spot
        ? todayOpeningHoursLabel(experience.openingHours, DateTime.now())
        : null;

    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        alignment: AlignmentDirectional.bottomStart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    child: const Icon(Icons.sticky_note_2_outlined),
                  ),
                  Flexible(
                    child: Text(
                      experience.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              if (hoursLabel != null) ...[
                const SizedBox(height: 8),
                Text(
                  hoursLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                experience.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Visibility(
                visible: experience.tags.isNotEmpty,
                child: Text(
                  "Características:",
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: experience.tags.map((tag) {
                  return Chip(
                    backgroundColor: const Color(0xFF5B6842),
                    side: BorderSide.none,
                    label: Text(
                      tag.name,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
