import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/config/themes.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 8, 16, 4),
        child: Row(
          children: [
            Image.asset(
              'assets/logo/logo_experimenta.png',
              height: 80,
              fit: BoxFit.contain,
            ),
            const Spacer(),
            Material(
              color: kBrandGreen,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context
                    .read<NavigationCubit>()
                    .navigateTo(appPage: AppPage.login),
                child: const Padding(
                  padding: EdgeInsets.all(9),
                  child: Icon(Icons.settings, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
