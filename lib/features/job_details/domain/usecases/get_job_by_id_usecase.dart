import '../entities/job_entity.dart';
import '../repositories/job_repository.dart';

class GetJobByIdUseCase {
  final JobRepository repository;

  GetJobByIdUseCase(this.repository);

  Future<JobEntity> call(int id) async {
    return await repository.getJobById(id);
  }
}
