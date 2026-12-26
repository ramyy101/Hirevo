import '../../data/models/application_model.dart';
import '../repositories/application_repository.dart';

class CreateApplicationUseCase {
  final ApplicationRepository repository;

  CreateApplicationUseCase(this.repository);

  Future<ApplicationModel> call(ApplicationModel application) {
    return repository.createApplication(application);
  }
}
