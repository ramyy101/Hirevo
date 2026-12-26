import '../entities/job_entity.dart';
import '../repositories/job_repository.dart';

class SearchJobsUseCase {
  final JobRepository repository;

  SearchJobsUseCase(this.repository);

  Future<List<JobEntity>> call({
    String? query,
    String? location,
    String? type,
    String? category,
    String? experience,
  }) {
    return repository.searchJobs(
      query: query,
      location: location,
      type: type,
      category: category,
      experience: experience,
    );
  }
}
