import 'dart:io';

import 'package:dio/dio.dart';

import '../models/application_model.dart';

class ApplicationRemoteDataSource {
  final Dio dio;

  ApplicationRemoteDataSource(this.dio);

  Future<ApplicationModel> createApplication(
    ApplicationModel application,
  ) async {
    final response = await dio.post(
      '/api/Applications',
      data: application.toJson(),
    );

    return ApplicationModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> uploadCv(File file) async {
    final fileName = file.path.split(Platform.pathSeparator).last;

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    final response = await dio.post(
      '/api/Applications/upload-cv',
      data: formData,
    );

    return response.data['cvUrl'] as String;
  }

  Future<List<ApplicationModel>> getApplications() async {
    final response = await dio.get('/api/Applications');

    final List<dynamic> data = response.data;

    return data
        .map((json) => ApplicationModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ApplicationModel> getApplication(int id) async {
    final response = await dio.get('/api/Applications/$id');

    return ApplicationModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteApplication(int id) async {
    await dio.delete('/api/Applications/$id');
  }
}
