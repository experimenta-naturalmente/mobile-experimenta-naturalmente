import 'package:flutter/material.dart';
import 'package:turismo_rural_frontend/core/data/models/experience_category.dart';

class ExperienceCategoryTabView extends StatelessWidget {
  final Set<ExperienceCategory> tabs;
  final ExperienceCategory selectedCategory;
  final Function(ExperienceCategory) onCategorySelected;

  const ExperienceCategoryTabView({
    super.key,
    required this.tabs,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...tabs.map(
              (category) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  padding: const EdgeInsets.all(8.0),
                  label: Text(category.name),
                  selected: category == selectedCategory,
                  onSelected: (selected) {
                    onCategorySelected(category);
                  },
                ),
              ),
            ),
            // Espaço extra para o último item não ficar colado/cortado na borda
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
