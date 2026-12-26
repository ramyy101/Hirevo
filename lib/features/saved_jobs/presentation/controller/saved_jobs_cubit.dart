import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/saved_job_model.dart';
import '../../domain/usecases/get_saved_jobs_usecase.dart';
import '../../domain/usecases/remove_saved_job_usecase.dart';
import '../../domain/usecases/save_job_usecase.dart';

part 'saved_jobs_state.dart';

class SavedJobsCubit extends Cubit<SavedJobsState> {
  final GetSavedJobsUseCase getSavedJobsUseCase;
  final SaveJobUseCase saveJobUseCase;
  final RemoveSavedJobUseCase removeSavedJobUseCase;

  SavedJobsCubit({
    required this.getSavedJobsUseCase,
    required this.saveJobUseCase,
    required this.removeSavedJobUseCase,
  }) : super(const SavedJobsInitial());

  Future<void> getSavedJobs() async {
    emit(const SavedJobsLoading());

    try {
      final jobs = await getSavedJobsUseCase();

      emit(SavedJobsLoaded(jobs));
    } catch (e) {
      emit(SavedJobsError(e.toString()));
    }
  }

  Future<void> saveJob(int jobId) async {
    try {
      await saveJobUseCase(jobId);
      await getSavedJobs();
    } catch (e) {
      emit(SavedJobsError(e.toString()));
    }
  }

  Future<void> removeSavedJob(int jobId) async {
    try {
      await removeSavedJobUseCase(jobId);
      await getSavedJobs();
    } catch (e) {
      emit(SavedJobsError(e.toString()));
    }
  }
}
