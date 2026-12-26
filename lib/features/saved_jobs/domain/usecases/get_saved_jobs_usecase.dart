import '../../data/models/saved_job_model.dart';
import '../repositories/saved_job_repository.dart';

class GetSavedJobsUseCase {
  final SavedJobRepository repository;

  GetSavedJobsUseCase(this.repository);

  Future<List<SavedJobModel>> call() async {
    return await repository.getSavedJobs();
  }
}
