import '../entities/aed_entity.dart';

abstract class AEDRepository {
  /// Fetches all raw AED records from the GeoJSON dataset
  Future<List<AEDEntity>> getAllAEDs();
}