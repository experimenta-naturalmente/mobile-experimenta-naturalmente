import 'package:flutter/material.dart';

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
            : textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

BoxDecoration homeCardDecoration(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return BoxDecoration(
    color: Color.alphaBlend(
      colorScheme.primaryContainer.withOpacity(0.35),
      colorScheme.surface,
    ),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: colorScheme.onSurface.withOpacity(0.75)),
  );
}
