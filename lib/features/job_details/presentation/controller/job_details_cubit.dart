import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/job_entity.dart';
import '../../domain/usecases/get_job_by_id_usecase.dart';

part 'job_details_state.dart';

class JobDetailsCubit extends Cubit<JobDetailsState> {
  final GetJobByIdUseCase getJobByIdUseCase;

  JobDetailsCubit(this.getJobByIdUseCase) : super(const JobDetailsInitial());

  Future<void> getJobById(int id) async {
    emit(const JobDetailsLoading());

    try {
      final job = await getJobByIdUseCase(id);

      emit(JobDetailsLoaded(job));
    } catch (e) {
      emit(JobDetailsError(e.toString()));
    }
  }
}
