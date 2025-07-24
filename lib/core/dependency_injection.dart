/* import 'package:aplicacion_movil/features/rutas/data/datasources/auth_remote_data_source.dart';
import 'package:aplicacion_movil/features/rutas/data/datasources/location_data_source.dart';
import 'package:aplicacion_movil/features/rutas/data/repositories/auth_repository_impl.dart';
import 'package:aplicacion_movil/features/rutas/data/repositories/gps_data_source_impl.dart';
import 'package:aplicacion_movil/features/rutas/data/repositories/location_repository_implement.dart';
import 'package:aplicacion_movil/features/rutas/domain/datasources/auth_remote_data_source.dart';
import 'package:aplicacion_movil/features/rutas/domain/datasources/location_data_source.dart';
import 'package:aplicacion_movil/features/rutas/domain/repositories/auth_repository.dart';
import 'package:aplicacion_movil/features/rutas/domain/repositories/gps_data_repository.dart';
import 'package:aplicacion_movil/features/rutas/domain/usecases/get_user_location_usecase.dart';
import 'package:aplicacion_movil/features/rutas/domain/usecases/login_user.dart';
import 'package:aplicacion_movil/features/rutas/presentation/bloc/gps_bloc/gps_bloc.dart';
import 'package:aplicacion_movil/features/rutas/presentation/bloc/login_bloc/login_bloc.dart'; */
import 'package:app_transporte/data/datasources/location_data_source.dart';
import 'package:app_transporte/data/repositories/gps_data_source_impl.dart';
import 'package:app_transporte/data/repositories/location_repository_implement.dart';
import 'package:app_transporte/domain/datasource/auth_remote_data_source.dart';
import 'package:app_transporte/domain/datasource/location_data_source.dart';
import 'package:app_transporte/domain/repositories/gps_data_repository.dart';
import 'package:app_transporte/domain/repositories/localRepository.dart';
import 'package:app_transporte/domain/usecases/get_user_location_usecase.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';




final GetIt locator = GetIt.instance;

void setupLocator() {
  // Inyección de DataSource
  locator.registerLazySingleton<LocationDataSource>(() => LocationDataSourceImpl());

  // Inyección de Repositorio
  locator.registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(locator<LocationDataSource>()));
  locator.registerLazySingleton<GpsDataRepository>(() => GpsDataSourceImpl(),);
  
  // Inyección de UseCase
  locator.registerLazySingleton<GetUserLocationUseCase>(
      () => GetUserLocationUseCase(locator<LocationRepository>(),locator<GpsDataRepository>()));

      

  // Registra SupabaseClient
  locator.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  /* // Registra el AuthRemoteDataSource con SupabaseClient
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(locator<SupabaseClient>()),
  );

  // Registra el AuthRepository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(locator<AuthRemoteDataSource>()),
  );

  // Registra el UseCase
  locator.registerLazySingleton<LoginUser>(
    () => LoginUser(locator<AuthRepository>()),
  );

  // Registra el Bloc
  locator.registerFactory<LoginBloc>(
    () => LoginBloc(locator<LoginUser>()),
  ); */

}
