import '../../../job_details/domain/entities/job_entity.dart';

abstract class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final List<JobEntity> jobs;

  const HomeLoaded(this.jobs);
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);
}
