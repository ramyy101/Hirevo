import '../../data/models/saved_job_model.dart';

abstract class SavedJobRepository {
  Future<List<SavedJobModel>> getSavedJobs();

  Future<SavedJobModel> saveJob(int jobId);

  Future<void> removeSavedJob(int jobId);
}
