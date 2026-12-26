import 'dart:io';

import '../../domain/repositories/application_repository.dart';
import '../datasource/application_remote_data_source.dart';
import '../models/application_model.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  final ApplicationRemoteDataSource remoteDataSource;

  ApplicationRepositoryImpl(this.remoteDataSource);

  @override
  Future<ApplicationModel> createApplication(ApplicationModel application) {
    return remoteDataSource.createApplication(application);
  }

  @override
  Future<List<ApplicationModel>> getApplications() {
    return remoteDataSource.getApplications();
  }

  @override
  Future<ApplicationModel> getApplication(int id) {
    return remoteDataSource.getApplication(id);
  }

  @override
  Future<void> deleteApplication(int id) {
    return remoteDataSource.deleteApplication(id);
  }

  @override
  Future<String> uploadCv(File file) {
    return remoteDataSource.uploadCv(file);
  }
}
