import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/experience_category.dart';
import 'package:turismo_rural_frontend/core/services/location/user_location_cubit.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/backgrounds/double_circle.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/empty_list.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/loading_indicator.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_bloc.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_event.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_state.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_category_tabview.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/widgets/experience_list_item.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen();

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  final SearchController _searchController = SearchController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<UserLocationCubit>().refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  Set<Experience> _filterExperiences(Set<Experience> experiences) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return experiences;
    }

    return experiences.where((experience) {
      final nameMatch = experience.name.toLowerCase().contains(query);
      final descriptionMatch =
          experience.description.toLowerCase().contains(query);
      final tagsMatch = experience.tags.any(
        (tag) => tag.name.toLowerCase().contains(query),
      );
      return nameMatch || descriptionMatch || tagsMatch;
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: BlocBuilder<ExperienceBloc, ExperienceState>(
        builder: (BuildContext context, ExperienceState state) {
          if (state is ExperienceInitialState) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              context.read<ExperienceBloc>().add(LoadExperienceCategories());
            });
            return const LoadingIndicator();
          }
          if (state is ExperienceCategoriesLoadingState) {
            return const LoadingIndicator();
          }
          if (state is ExperienceListLoadingState) {
            return Stack(
              children: [
                DoubleCircle(),
                Column(
                  children: [
                    _buildExperienceListHeader(
                      state.categories,
                      state.selectedCategory,
                      context,
                    ),
                    const LoadingIndicator(),
                  ],
                ),
              ],
            );
          }
          if (state is ExperienceListLoadSuccessState) {
            final filteredExperiences = _filterExperiences(state.experiences);
            return Stack(
              children: [
                DoubleCircle(),
                Column(
                  children: [
                    _buildExperienceListHeader(
                      state.categories,
                      state.selectedCategory,
                      context,
                    ),
                    Expanded(
                      child: _buildExperiencesList(
                        filteredExperiences,
                        state.selectedCategory,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
          return Container();
        },
      ),
    );
  }

  Widget _buildExperienceListHeader(
    Set<ExperienceCategory> tabs,
    ExperienceCategory selectedCategory,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0, top: 16.0),
      child: Column(
        children: [
          SearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            leading: const Icon(Icons.search),
            hintText: 'O que você deseja buscar?',
            trailing: [
              if (_searchQuery.isNotEmpty)
                IconButton.outlined(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ExperienceCategoryTabView(
              tabs: tabs,
              selectedCategory: selectedCategory,
              onCategorySelected: (category) {
                context.read<ExperienceBloc>().add(
                      ExperienceCategoryChanged(category, tabs),
                    );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperiencesList(
    Set<Experience> experiences,
    ExperienceCategory selectedCategory,
  ) {
    if (experiences.isEmpty) {
      final hasSearch = _searchQuery.trim().isNotEmpty;
      return SizedBox(
        width: double.infinity,
        child: EmptyList(
          message: hasSearch
              ? 'Nenhum resultado para "$_searchQuery"'
              : 'Nenhum ${selectedCategory.name.toLowerCase()} disponível',
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      itemCount: experiences.length,
      itemBuilder: (BuildContext context, int index) {
        return ExperienceListItem(
          experience: experiences.elementAt(index),
          onTap: () => context.read<NavigationCubit>().navigateTo(
                appPage: AppPage.experiences,
                item: experiences.elementAt(index),
              ),
        );
      },
    );
  }
}
