part of 'job_details_cubit.dart';

abstract class JobDetailsState {
  const JobDetailsState();
}

class JobDetailsInitial extends JobDetailsState {
  const JobDetailsInitial();
}

class JobDetailsLoading extends JobDetailsState {
  const JobDetailsLoading();
}

class JobDetailsLoaded extends JobDetailsState {
  final JobEntity job;

  const JobDetailsLoaded(this.job);
}

class JobDetailsError extends JobDetailsState {
  final String message;

  const JobDetailsError(this.message);
}
