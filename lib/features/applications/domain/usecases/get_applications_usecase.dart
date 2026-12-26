import '../../data/models/application_model.dart';
import '../repositories/application_repository.dart';

class GetApplicationsUseCase {
  final ApplicationRepository repository;

  GetApplicationsUseCase(this.repository);

  Future<List<ApplicationModel>> call() {
    return repository.getApplications();
  }
}
