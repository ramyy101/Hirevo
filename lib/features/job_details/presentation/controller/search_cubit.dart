import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/search_jobs_usecase.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchJobsUseCase searchJobsUseCase;

  SearchCubit(this.searchJobsUseCase) : super(const SearchInitial());

  Future<void> searchJobs({
    String? query,
    String? location,
    String? type,
    String? category,
    String? experience,
  }) async {
    emit(const SearchLoading());

    try {
      final jobs = await searchJobsUseCase(
        query: query,
        location: location,
        type: type,
        category: category,
        experience: experience,
      );

      emit(SearchLoaded(jobs));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }
}
