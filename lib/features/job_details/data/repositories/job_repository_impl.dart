import '../../domain/entities/job_entity.dart';
import '../../domain/repositories/job_repository.dart';
import '../datasource/job_remote_data_source.dart';

class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource remoteDataSource;

  JobRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<JobEntity>> getJobs() async {
    return await remoteDataSource.getJobs();
  }

  @override
  Future<List<JobEntity>> searchJobs({
    String? query,
    String? location,
    String? type,
    String? category,
    String? experience,
  }) async {
    return await remoteDataSource.searchJobs(
      query: query,
      location: location,
      type: type,
      category: category,
      experience: experience,
    );
  }

  @override
  Future<JobEntity> getJobById(int id) async {
    return await remoteDataSource.getJobById(id);
  }
}
