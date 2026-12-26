import '../../features/applications/domain/usecases/upload_cv_usecase.dart';
import '../../features/home/presentation/controller/home_cubit.dart';
import '../../features/job_details/data/datasource/job_remote_data_source.dart';
import '../../features/job_details/data/repositories/job_repository_impl.dart';
import '../../features/job_details/domain/repositories/job_repository.dart';
import '../../features/job_details/domain/usecases/search_jobs_usecase.dart';
import '../../features/job_details/presentation/controller/search_cubit.dart';
import '../network/api_client.dart';
import '../../features/job_details/domain/usecases/get_job_by_id_usecase.dart';
import '../../features/job_details/presentation/controller/job_details_cubit.dart';
import '../../features/saved_jobs/data/datasource/saved_job_remote_data_source.dart';
import '../../features/saved_jobs/data/repositories/saved_job_repository_impl.dart';
import '../../features/saved_jobs/domain/repositories/saved_job_repository.dart';
import '../../features/saved_jobs/domain/usecases/get_saved_jobs_usecase.dart';
import '../../features/saved_jobs/domain/usecases/remove_saved_job_usecase.dart';
import '../../features/saved_jobs/domain/usecases/save_job_usecase.dart';
import '../../features/saved_jobs/presentation/controller/saved_jobs_cubit.dart';
import '../../features/applications/data/datasource/application_remote_data_source.dart';
import '../../features/applications/data/repositories/application_repository_impl.dart';
import '../../features/applications/domain/repositories/application_repository.dart';
import '../../features/applications/domain/usecases/create_application_usecase.dart';
import '../../features/applications/domain/usecases/delete_application_usecase.dart';
import '../../features/applications/domain/usecases/get_application_usecase.dart';
import '../../features/applications/domain/usecases/get_applications_usecase.dart';
import '../../features/applications/presentation/controller/applications_cubit.dart';

class Injection {
  static final ApiClient apiClient = ApiClient();

  static final JobRemoteDataSource jobRemoteDataSource = JobRemoteDataSource(
    apiClient.dio,
  );

  static final JobRepository jobRepository = JobRepositoryImpl(
    jobRemoteDataSource,
  );

  static HomeCubit createHomeCubit() {
    return HomeCubit(jobRepository);
  }

  static JobDetailsCubit createJobDetailsCubit() {
    return JobDetailsCubit(GetJobByIdUseCase(jobRepository));
  }

  static SearchJobsUseCase createSearchJobsUseCase() {
    return SearchJobsUseCase(jobRepository);
  }

  static SearchCubit createSearchCubit() {
    return SearchCubit(createSearchJobsUseCase());
  }

  static final SavedJobRemoteDataSource savedJobRemoteDataSource =
      SavedJobRemoteDataSource(apiClient.dio);

  static final SavedJobRepository savedJobRepository = SavedJobRepositoryImpl(
    savedJobRemoteDataSource,
  );
  static SavedJobsCubit createSavedJobsCubit() {
    return SavedJobsCubit(
      getSavedJobsUseCase: GetSavedJobsUseCase(savedJobRepository),
      saveJobUseCase: SaveJobUseCase(savedJobRepository),
      removeSavedJobUseCase: RemoveSavedJobUseCase(savedJobRepository),
    );
  }

  static final ApplicationRemoteDataSource applicationRemoteDataSource =
      ApplicationRemoteDataSource(apiClient.dio);

  static final ApplicationRepository applicationRepository =
      ApplicationRepositoryImpl(applicationRemoteDataSource);

  static ApplicationsCubit createApplicationsCubit() {
    return ApplicationsCubit(
      createApplicationUseCase: CreateApplicationUseCase(applicationRepository),
      getApplicationsUseCase: GetApplicationsUseCase(applicationRepository),
      getApplicationUseCase: GetApplicationUseCase(applicationRepository),
      uploadCvUseCase: UploadCvUseCase(applicationRepository),
      deleteApplicationUseCase: DeleteApplicationUseCase(applicationRepository),
    );
  }
}
