import '../repositories/application_repository.dart';

class DeleteApplicationUseCase {
  final ApplicationRepository repository;

  DeleteApplicationUseCase(this.repository);

  Future<void> call(int id) {
    return repository.deleteApplication(id);
  }
}
