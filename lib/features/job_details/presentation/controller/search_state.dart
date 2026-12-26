import '../../domain/entities/job_entity.dart';

abstract class SearchState {
  const SearchState();
}

class SearchInitial extends SearchState {
  const SearchInitial();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchLoaded extends SearchState {
  final List<JobEntity> jobs;

  const SearchLoaded(this.jobs);
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);
}
