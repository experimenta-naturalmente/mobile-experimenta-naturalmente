import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/config/themes.dart';
import 'package:turismo_rural_frontend/core/data/models/experience.dart';
import 'package:turismo_rural_frontend/core/data/models/touristic_route.dart';
import 'package:turismo_rural_frontend/core/services/location/user_location_cubit.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/gradient_text.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_bloc.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_state.dart';
import 'package:turismo_rural_frontend/features/auth/presentation/screens/login.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_bloc.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_event.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_state.dart';
import 'package:turismo_rural_frontend/features/experiences/presentation/screens/experience_screen.dart';
import 'package:turismo_rural_frontend/features/favorites/bloc/favorites_cubit.dart';
import 'package:turismo_rural_frontend/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:turismo_rural_frontend/features/home/presentation/screens/home.dart';
import 'package:turismo_rural_frontend/features/maps/presentation/screens/map_screen.dart';
import 'package:turismo_rural_frontend/features/routes/bloc/route_bloc.dart';
import 'package:turismo_rural_frontend/features/routes/bloc/route_event.dart';
import 'package:turismo_rural_frontend/features/routes/bloc/route_state.dart';
import 'package:turismo_rural_frontend/features/routes/presentation/screens/route_screen.dart';
import 'package:turismo_rural_frontend/features/signup/bloc/signup_bloc.dart';
import 'package:turismo_rural_frontend/features/signup/bloc/signup_event.dart';
import 'package:turismo_rural_frontend/features/signup/bloc/signup_state.dart';
import 'package:turismo_rural_frontend/features/signup/presentation/screens/signup_handler.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<AppPage> _tabs(bool isLoggedIn) {
    return [
      AppPage.home,
      AppPage.experiences,
      AppPage.maps,
      if (isLoggedIn) AppPage.favorites,
      AppPage.login,
    ];
  }

  List<_BottomBarItem> _destinations(bool isLoggedIn) {
    return [
      const _BottomBarItem(
        icon: Icon(Icons.home_outlined),
        label: 'Home',
      ),
      const _BottomBarItem(
        icon: ImageIcon(AssetImage('assets/icons/book.png')),
        label: 'Experiências',
      ),
      const _BottomBarItem(
        icon: Icon(Icons.map_outlined),
        label: 'Mapa',
      ),
      if (isLoggedIn)
        const _BottomBarItem(
          icon: Icon(Icons.favorite_border),
          label: 'Favoritos',
        ),
      const _BottomBarItem(
        icon: Icon(Icons.person_outline),
        label: 'Perfil',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await navigatorReturn(context);
        }
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<LoginBloc, LoginState>(
            listener: (context, loginState) {
              if (loginState is! ProfileState &&
                  context.read<NavigationCubit>().state.currentPage ==
                      AppPage.favorites) {
                context
                    .read<NavigationCubit>()
                    .navigateTo(appPage: AppPage.home);
              }
            },
          ),
          BlocListener<LoginBloc, LoginState>(
            listenWhen: (previous, current) =>
                (previous is ProfileState) != (current is ProfileState),
            listener: _onLoginChanged,
          ),
        ],
        child: BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (previous, current) =>
              previous.currentPage != current.currentPage ||
              previous.selectedItem != current.selectedItem,
          listener: _onNavigationChanged,
          child: BlocBuilder<NavigationCubit, NavigationState>(
            builder: (context, state) {
              return BlocBuilder<LoginBloc, LoginState>(
                builder: (context, loginState) {
                  final isLoggedIn = loginState is ProfileState;
                  final tabs = _tabs(isLoggedIn);
                  return Scaffold(
                    appBar: _getAppBar(context, state.currentPage),
                    resizeToAvoidBottomInset: true,
                    bottomNavigationBar: _BottomBar(
                      onDestinationSelected: (int index) {
                        context
                            .read<NavigationCubit>()
                            .navigateTo(appPage: tabs[index]);
                      },
                      selectedIndex: getTabIndex(state.currentPage, tabs),
                      items: _destinations(isLoggedIn),
                    ),
                    body: _getPage(state),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _onLoginChanged(BuildContext context, LoginState loginState) {
    final favoritesCubit = context.read<FavoritesCubit>();
    final locationCubit = context.read<UserLocationCubit>();
    final uid = firebase_auth.FirebaseAuth.instance.currentUser?.uid;
    if (loginState is ProfileState && uid != null) {
      favoritesCubit.load(uid);
      locationCubit.load(uid);
    } else {
      favoritesCubit.clear();
      locationCubit.clear();
    }
  }

  void _onNavigationChanged(BuildContext context, NavigationState state) {
    if (state.currentPage == AppPage.experiences) {
      final item = state.selectedItem;
      if (item is Experience) {
        context.read<ExperienceBloc>().add(ExperienceSelected(item));
      } else if (item is int) {
        context.read<ExperienceBloc>().add(LoadExperienceDetails(item));
      } else {
        context.read<ExperienceBloc>().add(LoadExperienceCategories());
      }
      return;
    }

    if (state.currentPage == AppPage.routes &&
        state.selectedItem is TouristicRoute) {
      context
          .read<RouteBloc>()
          .add(RouteSelected(state.selectedItem as TouristicRoute));
    }
  }

  int getTabIndex(AppPage page, List<AppPage> tabs) {
    if (page == AppPage.register) {
      return tabs.indexOf(AppPage.login);
    }
    final index = tabs.indexOf(page);
    return index >= 0 ? index : 0;
  }

  Widget _getPage(NavigationState state) {
    switch (state.currentPage) {
      case AppPage.home:
        return const HomeScreen();
      case AppPage.experiences:
        return const ExperiencesScreen();
      case AppPage.login:
        return const LoginScreen();
      case AppPage.register:
        return const SignUpHandler();
      case AppPage.routes:
        if (state.selectedItem is TouristicRoute) {
          return const RouteScreen();
        }
        return const HomeScreen();
      case AppPage.maps:
        return const MapScreen();
      case AppPage.favorites:
        return const FavoritesScreen();
      default:
        return Container();
    }
  }

  Future<bool> navigatorReturn(BuildContext context) async {
    final currPage = context.read<NavigationCubit>().state.currentPage;
    final prevItem = context.read<NavigationCubit>().state.previousItem;
    if (currPage == AppPage.home) {
      return true;
    } else if (currPage == AppPage.register) {
      final bool onInitial =
          context.read<SignUpBloc>().state is SignUpPageInitialState;
      if (onInitial) {
        context.read<NavigationCubit>().navigateTo(appPage: AppPage.home);
      } else {
        context.read<SignUpBloc>().add(const SignUpChangePage(previous: true));
      }
      return false;
    }
    if (currPage == AppPage.experiences) {
      final selectedExperience =
          context.read<NavigationCubit>().state.selectedItem;
      final previousPage = context.read<NavigationCubit>().state.previousPage;
      if (selectedExperience != null && previousPage != null) {
        context
            .read<NavigationCubit>()
            .navigateTo(appPage: previousPage, item: prevItem);
        return false;
      }
    }
    if (currPage == AppPage.routes) {
      final selectedRoute = context.read<NavigationCubit>().state.selectedItem;
      final previousPage = context.read<NavigationCubit>().state.previousPage;
      if (selectedRoute != null && previousPage != null) {
        context
            .read<NavigationCubit>()
            .navigateTo(appPage: previousPage, item: prevItem);
        return false;
      }
    }
    context.read<NavigationCubit>().navigateTo(appPage: AppPage.home);
    return false;
  }

  PreferredSizeWidget? _getAppBar(BuildContext context, AppPage currPage) {
    if (currPage == AppPage.home) {
      return null;
    }
    if (currPage == AppPage.login) {
      return null;
    }
    if (currPage == AppPage.experiences) {
      if (context.watch<ExperienceBloc>().state is! ExperienceDetailsState) {
        return null;
      }
    }
    if (currPage == AppPage.routes) {
      if (context.watch<RouteBloc>().state is! RouteDetailsState) {
        return null;
      }
    }
    if (currPage == AppPage.maps || currPage == AppPage.favorites) {
      return null;
    }
    final title = _getAppBarTitle(currPage);
    return AppBar(
      centerTitle: true,
      title: title.isEmpty
          ? null
          : GradientText(
              text: title,
            ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          navigatorReturn(context);
        },
      ),
    );
  }

  String _getAppBarTitle(AppPage currPage) {
    switch (currPage) {
      case AppPage.home:
        return 'Home';
      case AppPage.experiences:
        // AppBar só aparece nos detalhes; título "Experiências" removido.
        return '';
      case AppPage.maps:
        return 'Mapa';
      case AppPage.login:
        return 'Perfil';
      case AppPage.register:
        return 'Cadastro';
      case AppPage.routes:
        return 'Rotas';
      case AppPage.favorites:
        return 'Favoritos';
      default:
        return '';
    }
  }
}

class _BottomBarItem {
  final Widget icon;
  final String label;

  const _BottomBarItem({required this.icon, required this.label});
}

class _BottomBar extends StatelessWidget {
  final List<_BottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _BottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  static const _unselectedColor = Color(0xFF1D1B20);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _buildItem(items[i],
                      selected: i == selectedIndex, index: i),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    _BottomBarItem item, {
    required bool selected,
    required int index,
  }) {
    final color = selected ? kBrandGreen : _unselectedColor;
    return InkWell(
      onTap: () => onDestinationSelected(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconTheme(
            data: IconThemeData(color: color, size: 24),
            child: item.icon,
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 26,
            height: 3,
            decoration: BoxDecoration(
              color: selected ? kBrandGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
