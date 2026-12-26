import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/application_model.dart';
import '../../domain/usecases/create_application_usecase.dart';
import '../../domain/usecases/delete_application_usecase.dart';
import '../../domain/usecases/get_application_usecase.dart';
import '../../domain/usecases/get_applications_usecase.dart';
import '../../domain/usecases/upload_cv_usecase.dart';

part 'applications_state.dart';

class ApplicationsCubit extends Cubit<ApplicationsState> {
  final CreateApplicationUseCase createApplicationUseCase;
  final GetApplicationsUseCase getApplicationsUseCase;
  final GetApplicationUseCase getApplicationUseCase;
  final DeleteApplicationUseCase deleteApplicationUseCase;
  final UploadCvUseCase uploadCvUseCase;

  ApplicationsCubit({
    required this.createApplicationUseCase,
    required this.getApplicationsUseCase,
    required this.getApplicationUseCase,
    required this.deleteApplicationUseCase,
    required this.uploadCvUseCase,
  }) : super(const ApplicationsInitial());

  Future<void> getApplications() async {
    emit(const ApplicationsLoading());

    try {
      final applications = await getApplicationsUseCase();

      emit(ApplicationsLoaded(applications));
    } catch (e) {
      emit(ApplicationsError(e.toString()));
    }
  }

  Future<void> getApplication(int id) async {
    emit(const ApplicationsLoading());

    try {
      final application = await getApplicationUseCase(id);

      emit(ApplicationsLoaded([application]));
    } catch (e) {
      emit(ApplicationsError(e.toString()));
    }
  }

  Future<void> createApplication(ApplicationModel application) async {
    emit(const ApplicationsLoading());

    try {
      final createdApplication = await createApplicationUseCase(application);

      emit(ApplicationCreated(createdApplication));
    } catch (e) {
      emit(ApplicationsError(e.toString()));
    }
  }

  Future<String> uploadCv(File file) async {
    return uploadCvUseCase(file);
  }

  Future<void> deleteApplication(int id) async {
    try {
      await deleteApplicationUseCase(id);

      await getApplications();
    } catch (e) {
      emit(ApplicationsError(e.toString()));
    }
  }
}
