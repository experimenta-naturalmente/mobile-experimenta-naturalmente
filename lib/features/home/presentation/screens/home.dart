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
            const ColoredBox(color: Colors.white),
            const _TopCircle(),
            const _BottomLeftCircle(),
            const _BackgroundLeaves(),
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

const _circleColor = Color(0xFFDEF8B7);

class _TopCircle extends StatelessWidget {
  const _TopCircle();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 1.64;
    return Positioned(
      top: -size * 0.76,
      left: -size * 0.39,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: _circleColor,
        ),
      ),
    );
  }
}

class _BottomLeftCircle extends StatelessWidget {
  const _BottomLeftCircle();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 1.29;
    return Positioned(
      bottom: -size * 0.75,
      left: -size * 0.59,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _circleColor.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _BackgroundLeaves extends StatelessWidget {
  const _BackgroundLeaves();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: 30,
              right: 0,
              width: width * 0.3,
              child: Image.asset('assets/backgrounds/leaf_orange.png'),
            ),
            Positioned(
              bottom: -width * 0.234,
              left: width * 0.11,
              width: width * 0.906,
              child: Image.asset('assets/backgrounds/leaf_brown.png'),
            ),
          ],
        ),
      ),
    );
  }
}
