import '../../data/models/saved_job_model.dart';
import '../repositories/saved_job_repository.dart';

class SaveJobUseCase {
  final SavedJobRepository repository;

  SaveJobUseCase(this.repository);

  Future<SavedJobModel> call(int jobId) async {
    return await repository.saveJob(jobId);
  }
}
