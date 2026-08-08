import 'package:get_it/get_it.dart';
import 'data/datasources/aed_local_datasource.dart';
import 'data/repositories/aed_repository_impl.dart';
import 'domain/repositories/aed_repository.dart';
import 'domain/usecases/get_all_aeds_usecase.dart';
import 'domain/usecases/rank_aeds_usecase.dart';
import 'presentation/bloc/aed_bloc.dart';

final sl = GetIt.instance; // sl = Service Locator

Future<void> initServiceLocator() async {
  // 1. BLoC
  sl.registerFactory(
        () => AEDBloc(
      getAllAEDsUseCase: sl(),
      rankAEDsUseCase: sl(),
    ),
  );

  // 2. Use Cases
  sl.registerLazySingleton(() => GetAllAEDsUseCase(sl()));
  sl.registerLazySingleton(() => RankAEDsUseCase());

  // 3. Repository
  sl.registerLazySingleton<AEDRepository>(
        () => AEDRepositoryImpl(localDataSource: sl()),
  );

  // 4. Data Sources
  sl.registerLazySingleton<AEDLocalDataSource>(
        () => AEDLocalDataSourceImpl(),
  );
}