import '../repositories/saved_job_repository.dart';

class RemoveSavedJobUseCase {
  final SavedJobRepository repository;

  RemoveSavedJobUseCase(this.repository);

  Future<void> call(int jobId) async {
    await repository.removeSavedJob(jobId);
  }
}
