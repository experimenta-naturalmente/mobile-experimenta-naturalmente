import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';
import 'package:fluttericon/font_awesome_icons.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle detailsBodyStyle(BuildContext context) => GoogleFonts.josefinSans(
      textStyle: Theme.of(context).textTheme.bodyLarge,
      fontSize: 15,
      height: 23 / 15,
      color: Colors.black,
    );

class DetailsSectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const DetailsSectionTitle({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.black),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            style: GoogleFonts.josefinSans(
              textStyle: Theme.of(context).textTheme.titleLarge,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

class ExperienceSocialLinks extends StatelessWidget {
  const ExperienceSocialLinks({super.key});

  static const _links = [
    (Icons.smart_display_outlined, 'Youtube'),
    (FontAwesome5.instagram, 'Instagram'),
    (FontAwesome.facebook, 'Facebook'),
    (Icons.tiktok, 'TikTok'),
  ];

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.josefinSans(
      textStyle: Theme.of(context).textTheme.bodyLarge,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Colors.black,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 33),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (icon, label) in _links)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 32,
                  child: Icon(icon, size: 32, color: Colors.black),
                ),
                const SizedBox(height: 6),
                Text(label, style: labelStyle),
              ],
            ),
        ],
      ),
    );
  }
}
