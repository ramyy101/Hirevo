import 'dart:io';

import '../repositories/application_repository.dart';

class UploadCvUseCase {
  final ApplicationRepository repository;

  UploadCvUseCase(this.repository);

  Future<String> call(File file) {
    return repository.uploadCv(file);
  }
}
