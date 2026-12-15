import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/config/themes.dart';
import 'package:turismo_rural_frontend/core/data/repositories/experience_repository.dart';
import 'package:turismo_rural_frontend/core/data/repositories/route_repository.dart';
import 'package:turismo_rural_frontend/core/data/repositories/tag_repository.dart';
import 'package:turismo_rural_frontend/core/data/repositories/user_data_repository.dart';
import 'package:turismo_rural_frontend/core/data/repositories/user_repository.dart';
import 'package:turismo_rural_frontend/core/services/file/file_service.dart';
import 'package:turismo_rural_frontend/core/services/location/location_service.dart';
import 'package:turismo_rural_frontend/core/services/location/user_location_cubit.dart';
import 'package:turismo_rural_frontend/core/services/maps/data/google_maps_api.dart';
import 'package:turismo_rural_frontend/core/services/maps/maps.dart';
import 'package:turismo_rural_frontend/features/auth/bloc/login_bloc.dart';
import 'package:turismo_rural_frontend/features/experiences/bloc/experience_bloc.dart';
import 'package:turismo_rural_frontend/features/favorites/bloc/favorites_cubit.dart';
import 'package:turismo_rural_frontend/features/home/bloc/home_bloc.dart';
import 'package:turismo_rural_frontend/features/routes/bloc/route_bloc.dart';
import 'package:turismo_rural_frontend/features/signup/bloc/signup_bloc.dart';
import 'package:turismo_rural_frontend/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await dotenv.load();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  MainApp({super.key});
  final AppTheme _appThemes = AppTheme();
  final apiUrl = dotenv.env['API_URL'];

  @override
  Widget build(BuildContext context) {
    if (apiUrl == null) {
      throw Exception('API_URL not found in .env file');
    }
    final apiUri = Uri.parse(apiUrl!);
    return MultiProvider(
      providers: [
        Provider<IMapsService>(
          create: (_) => GoogleMapsService(),
        ),
        Provider<ExperienceRepository>(
          create: (_) => ExperienceRepository(apiUri: apiUri),
        ),
        Provider<TagRepository>(
          create: (_) => TagRepository(
            apiUri: apiUri,
          ),
        ),
        Provider<FileService>(
          create: (_) => FileService(),
        ),
        Provider<RouteRepository>(
          create: (_) => RouteRepository(
            apiUri: apiUri,
          ),
        ),
        Provider<UserRepository>(
          create: (_) => UserRepository(apiUri: apiUri),
        ),
        Provider<UserDataRepository>(
          create: (_) => UserDataRepository(apiUri: apiUri),
        ),
        Provider<LocationService>(
          create: (_) => LocationService(),
        ),
      ],
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => NavigationCubit(),
            ),
            BlocProvider(
              create: (context) => ExperienceBloc(
                experienceRepository:
                    Provider.of<ExperienceRepository>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => SignUpBloc(
                experienceRepository:
                    Provider.of<ExperienceRepository>(context, listen: false),
                tagRepository:
                    Provider.of<TagRepository>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => LoginBloc(
                userRepository:
                    Provider.of<UserRepository>(context, listen: false),
                experienceRepository:
                    Provider.of<ExperienceRepository>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => RouteBloc(
                routeRepository:
                    Provider.of<RouteRepository>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => FavoritesCubit(
                userDataRepository:
                    Provider.of<UserDataRepository>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => UserLocationCubit(
                userDataRepository:
                    Provider.of<UserDataRepository>(context, listen: false),
                locationService:
                    Provider.of<LocationService>(context, listen: false),
              ),
            ),
            BlocProvider(
              create: (context) => HomeBloc(
                experienceRepository:
                    Provider.of<ExperienceRepository>(context, listen: false),
                routeRepository:
                    Provider.of<RouteRepository>(context, listen: false),
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('pt', 'BR'),
            ],
            title: 'Experimenta São Chico',
            theme: _appThemes.lightTheme,
            home: MainScreen(),
          ),
        );
      },
    );
  }
}
