import '../entities/job_entity.dart';

abstract class JobRepository {
  Future<List<JobEntity>> getJobs();

  Future<List<JobEntity>> searchJobs({
    String? query,
    String? location,
    String? type,
    String? category,
    String? experience,
  });

  Future<JobEntity> getJobById(int id);
}
