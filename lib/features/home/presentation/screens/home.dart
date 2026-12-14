import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/core/widgets/shared/error_handler.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_bloc.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_event.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_state.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/event_carousel.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/home_header.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/routes_list.dart';
import 'package:turismo_rural_frontend/features/home/presentation/widgets/spots_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeInitial) {
          context.read<HomeBloc>().add(HomeLoadData());
        }
        if (state is HomeLoading || state is HomeInitial) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        if (state is HomeError) {
          return Center(
            child: ErrorHandler(
              error: state.error,
              onRetry: () => context.read<HomeBloc>().add(HomeLoadData()),
            ),
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            const _TopCircle(),
            const _BottomRightCircle(),
            RefreshIndicator(
              onRefresh: () async {
                final bloc = context.read<HomeBloc>()..add(HomeLoadData());
                await bloc.stream.firstWhere((s) => s is! HomeLoading);
              },
              child: const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeHeader(),
                    RoutesList(),
                    EventCarousel(),
                    SpotsList(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopCircle extends StatelessWidget {
  const _TopCircle();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 1.1;
    return Positioned(
      top: -size * 0.72,
      left: -size * 0.3,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.6),
        ),
      ),
    );
  }
}

class _BottomRightCircle extends StatelessWidget {
  const _BottomRightCircle();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 1.15;
    return Positioned(
      bottom: -size * 0.52,
      right: -size * 0.28,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
        ),
      ),
    );
  }
}
