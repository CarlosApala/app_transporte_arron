import 'package:app_transporte/core/dependency_injection.dart';
import 'package:app_transporte/data/datasources/linea_id_remote_data_source.dart';
import 'package:app_transporte/data/datasources/location_data_source.dart';
import 'package:app_transporte/data/repositories/gps_data_source_impl.dart';
import 'package:app_transporte/data/repositories/linea_id_repository_impl.dart';
import 'package:app_transporte/data/repositories/location_repository_implement.dart';
import 'package:app_transporte/domain/usecases/get_linea_by_id.dart';
import 'package:app_transporte/domain/usecases/get_user_location_usecase.dart';
import 'package:app_transporte/presentation/bloc/bloc/linea_id_bloc.dart';
import 'package:app_transporte/presentation/bloc/gps_bloc/gps_bloc.dart';

import 'package:app_transporte/presentation/screen/InicioScreen.dart';
import 'package:app_transporte/presentation/screen/UbicacionesMapPage.dart';
import 'package:app_transporte/presentation/screen/auth/Login.dart';
import 'package:app_transporte/utils/colors.dart';
import 'package:app_transporte/utils/config_red.dart';
import 'package:flutter/material.dart';
import 'package:app_transporte/presentation/screen/UserProfileScreen.dart';

import 'package:app_transporte/welcome_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as map;
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();

  await Supabase.initialize(url: Config.apikey, anonKey: Config.anonKey);
  String ACCESS_TOKEN = const String.fromEnvironment("ACCESS_TOKEN");
  map.MapboxOptions.setAccessToken(ACCESS_TOKEN);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (_) => GpsBloc(
                GetUserLocationUseCase(
                  LocationRepositoryImpl(LocationDataSourceImpl()),
                  GpsDataSourceImpl(),
                ),
              ),
        ),
        BlocProvider(
          create:
              (_) => LineaIdBloc(
                getLineaById: GetLineaById(
                  LineaIdRepositoryImpl(
                    remoteDataSource: LineaIdRemoteDataSourceMock(),
                  ),
                ),
              ),
        ),
      ],
      child: MaterialApp(
        title: 'MicroBusAp',
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.color4,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.color2,
            primary: AppColors.color2,
            secondary: AppColors.color3,
            background: AppColors.color4,
            surface: AppColors.color5,
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onBackground: AppColors.color1,
            onSurface: AppColors.color1,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.color2,
            elevation: 4,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
          cardTheme: CardTheme(
            color: AppColors.color5,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            margin: EdgeInsets.zero,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: AppColors.color2,
              textStyle: const TextStyle(fontSize: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              minimumSize: const Size(double.infinity, 50),
              elevation: 6,
            ),
          ),
          textTheme: const TextTheme(
            titleLarge: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.color1,
            ),
            bodyMedium: TextStyle(fontSize: 18, color: AppColors.color1),
          ),
          iconTheme: const IconThemeData(color: AppColors.color1, size: 28),
          switchTheme: SwitchThemeData(
            thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
              if (states.contains(MaterialState.selected)) {
                return AppColors.color3;
              }
              return Colors.grey.shade400;
            }),
            trackColor: MaterialStateProperty.resolveWith<Color>((states) {
              if (states.contains(MaterialState.selected)) {
                return AppColors.color3.withOpacity(0.5);
              }
              return Colors.grey.shade600;
            }),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.color3.withOpacity(0.1),
            labelStyle: const TextStyle(color: AppColors.color2),
            floatingLabelStyle: const TextStyle(color: AppColors.color3),
            prefixIconColor: AppColors.color1,
            suffixIconColor: AppColors.color1,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.color3.withOpacity(0.5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.color3, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade700, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade700, width: 2),
            ),
            hintStyle: TextStyle(color: AppColors.color2.withOpacity(0.7)),
          ),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const WelcomeScreen());
            case '/perfil':
              return MaterialPageRoute(
                builder: (_) => const UserProfileScreen(),
              );
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginPage());
            default:
              return MaterialPageRoute(
                builder:
                    (_) => const Scaffold(
                      body: Center(child: Text('Ruta no encontrada')),
                    ),
              );
          }
        },
      ),
    );
  }
}
