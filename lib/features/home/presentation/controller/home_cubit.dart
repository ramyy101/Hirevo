import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../job_details/domain/repositories/job_repository.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final JobRepository repository;

  HomeCubit(this.repository) : super(HomeInitial());

  Future<void> loadJobs() async {
    emit(HomeLoading());

    try {
      final jobs = await repository.getJobs();

      emit(HomeLoaded(jobs));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
