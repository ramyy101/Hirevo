part of 'applications_cubit.dart';

abstract class ApplicationsState {
  const ApplicationsState();
}

class ApplicationsInitial extends ApplicationsState {
  const ApplicationsInitial();
}

class ApplicationsLoading extends ApplicationsState {
  const ApplicationsLoading();
}

class ApplicationsLoaded extends ApplicationsState {
  final List<ApplicationModel> applications;

  const ApplicationsLoaded(this.applications);
}

class ApplicationCreated extends ApplicationsState {
  final ApplicationModel application;

  const ApplicationCreated(this.application);
}

class ApplicationsError extends ApplicationsState {
  final String message;

  const ApplicationsError(this.message);
}
