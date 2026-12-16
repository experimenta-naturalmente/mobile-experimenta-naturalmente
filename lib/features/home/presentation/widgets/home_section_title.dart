import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const homeCardBorderColor = Color(0xFF35325B);
const homeCardFillColor = Color(0xFFF5FFE8);

class HomeSectionTitle extends StatelessWidget {
  final String title;
  final bool subtitle;

  const HomeSectionTitle(this.title, {super.key, this.subtitle = false});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, subtitle ? 8 : 20, 20, 8),
      child: Text(
        title,
        style: subtitle
            ? textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)
            : GoogleFonts.josefinSans(
                textStyle: textTheme.titleLarge,
                fontWeight: FontWeight.w500,
              ),
      ),
    );
  }
}

BoxDecoration homeCardDecoration(BuildContext context) {
  return BoxDecoration(
    color: homeCardFillColor,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: homeCardBorderColor),
  );
}
