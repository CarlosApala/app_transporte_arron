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
import 'package:app_transporte/features/func_principal/data/datasources/location_data_source.dart';
import 'package:app_transporte/features/func_principal/data/datasources/ubicaciones_remote_data_source.dart';
import 'package:app_transporte/features/func_principal/data/repositories/enviar_ubicacion_repository_implement.dart';
import 'package:app_transporte/features/func_principal/data/repositories/gps_data_source_impl.dart';
import 'package:app_transporte/features/func_principal/data/repositories/location_repository_implement.dart';
import 'package:app_transporte/features/func_principal/domain/datasource/auth_remote_data_source.dart';
import 'package:app_transporte/features/func_principal/domain/datasource/location_data_source.dart';
import 'package:app_transporte/features/func_principal/domain/repositories/gps_data_repository.dart';
import 'package:app_transporte/features/func_principal/domain/repositories/localRepository.dart';
import 'package:app_transporte/features/func_principal/domain/usecases/enviar_ubicacion_use_case.dart';
import 'package:app_transporte/features/func_principal/domain/usecases/get_user_location_usecase.dart';
import 'package:app_transporte/features/func_principal/presentation/bloc/enviar_ubi_conductores/enviar_ubi_conductores_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';




final GetIt locator = GetIt.instance;

void setupLocator() {
  //injectar supabase

/*   locator.registerLazySingleton<SupabaseClient>(
  () => Supabase.instance.client,
);
 */
  // Inyección de DataSource

  locator.registerLazySingleton<LocationDataSource>(() => LocationDataSourceImpl());

  // Inyección de UseCase
  locator.registerLazySingleton<GetUserLocationUseCase>(
      () => GetUserLocationUseCase(locator<LocationRepository>(),locator<GpsDataRepository>()));     

  // Registra SupabaseClient
  locator.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);


  // Data sources
  locator.registerLazySingleton<EnviarUbicacionRemoteDataSource>(
    () => EnviarUbicacionRemoteDataSourceImpl(locator()),
  );

  // Repository
  locator.registerLazySingleton(() => EnviarUbicacionRepositoryImplement(remoteDataSource: locator()));

  // UseCase
  locator.registerLazySingleton(() => EnviarUbicacion(locator()));

  // Bloc
  locator.registerFactory(() => UbicacionConductoresBloc(enviarUbicacionUseCase: locator()));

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
