import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:turismo_rural_frontend/config/themes.dart';
import 'package:turismo_rural_frontend/core/data/models/event.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/spot.dart';
import 'package:turismo_rural_frontend/core/widgets/backgrounds/experience_details_background.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/event_details.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_about.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_location_tab.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/spot_details.dart';

class ExperienceTabBar extends StatelessWidget {
  final Experience experience;
  const ExperienceTabBar({super.key, required this.experience});

  static const List<Tab> myTabs = <Tab>[
    Tab(text: 'Sobre o Lugar'),
    Tab(text: 'Localização'),
    Tab(text: 'Detalhes'),
  ];

  static const _tabBarColor = Color(0xFFFFFBFF);
  static const _dividerColor = Color(0xFFDBE5DF);
  static const _unselectedLabelColor = Color(0xFF3F4945);

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.josefinSans(
      textStyle: Theme.of(context).textTheme.titleMedium,
      fontSize: 16,
    );

    return DefaultTabController(
      length: myTabs.length,
      child: Column(
        children: [
          ColoredBox(
            color: _tabBarColor,
            child: TabBar(
              tabs: myTabs,
              labelPadding: EdgeInsets.zero,
              labelStyle: labelStyle,
              unselectedLabelStyle: labelStyle,
              labelColor: Colors.black,
              unselectedLabelColor: _unselectedLabelColor,
              indicatorColor: kBrandGreen,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: _dividerColor,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(child: ExperienceDetailsBackground()),
                TabBarView(
                  children: [
                    ExperienceAbout(
                      experience: experience,
                    ),
                    ExperienceLocationTab(
                      experience: experience,
                    ),
                    if (experience.category.name == "Evento")
                      EventDetails(
                        event: experience as Event,
                      )
                    else
                      SpotDetails(
                        spot: experience as Spot,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
