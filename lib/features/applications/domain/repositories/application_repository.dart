import 'dart:io';

import '../../../applications/data/models/application_model.dart';

abstract class ApplicationRepository {
  Future<ApplicationModel> createApplication(ApplicationModel application);

  Future<List<ApplicationModel>> getApplications();

  Future<ApplicationModel> getApplication(int id);

  Future<void> deleteApplication(int id);

  Future<String> uploadCv(File file);
}
