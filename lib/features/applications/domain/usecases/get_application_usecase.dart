import '../../data/models/application_model.dart';
import '../repositories/application_repository.dart';

class GetApplicationUseCase {
  final ApplicationRepository repository;

  GetApplicationUseCase(this.repository);

  Future<ApplicationModel> call(int id) {
    return repository.getApplication(id);
  }
}
