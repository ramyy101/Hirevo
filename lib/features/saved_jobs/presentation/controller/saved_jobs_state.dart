part of 'saved_jobs_cubit.dart';

abstract class SavedJobsState {
  const SavedJobsState();
}

class SavedJobsInitial extends SavedJobsState {
  const SavedJobsInitial();
}

class SavedJobsLoading extends SavedJobsState {
  const SavedJobsLoading();
}

class SavedJobsLoaded extends SavedJobsState {
  final List<SavedJobModel> jobs;

  const SavedJobsLoaded(this.jobs);
}

class SavedJobsError extends SavedJobsState {
  final String message;

  const SavedJobsError(this.message);
}
