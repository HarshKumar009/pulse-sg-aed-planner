import '../../domain/entities/aed_entity.dart';
import '../../domain/repositories/aed_repository.dart';
import '../datasources/aed_local_datasource.dart';

class AEDRepositoryImpl implements AEDRepository {
  final AEDLocalDataSource localDataSource;

  AEDRepositoryImpl({required this.localDataSource});

  @override
  Future<List<AEDEntity>> getAllAEDs() async {
    final models = await localDataSource.getAEDsFromGeoJson();
    return models; // AEDModel inherits from AEDEntity
  }
}