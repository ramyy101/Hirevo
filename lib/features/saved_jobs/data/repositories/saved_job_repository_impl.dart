import '../../domain/repositories/saved_job_repository.dart';
import '../datasource/saved_job_remote_data_source.dart';
import '../models/saved_job_model.dart';

class SavedJobRepositoryImpl implements SavedJobRepository {
  final SavedJobRemoteDataSource remoteDataSource;

  SavedJobRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<SavedJobModel>> getSavedJobs() async {
    return await remoteDataSource.getSavedJobs();
  }

  @override
  Future<SavedJobModel> saveJob(int jobId) async {
    return await remoteDataSource.saveJob(jobId);
  }

  @override
  Future<void> removeSavedJob(int jobId) async {
    await remoteDataSource.removeSavedJob(jobId);
  }
}
