import '../entities/aed_entity.dart';
import '../repositories/aed_repository.dart';

class GetAllAEDsUseCase {
  final AEDRepository repository;

  GetAllAEDsUseCase(this.repository);

  Future<List<AEDEntity>> execute() async {
    return await repository.getAllAEDs();
  }
}