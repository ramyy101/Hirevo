import 'package:dio/dio.dart';

import '../models/saved_job_model.dart';

class SavedJobRemoteDataSource {
  final Dio dio;

  SavedJobRemoteDataSource(this.dio);

  Future<List<SavedJobModel>> getSavedJobs() async {
    final response = await dio.get('/api/SavedJobs');

    final data = response.data as List;

    return data
        .map((json) => SavedJobModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<SavedJobModel> saveJob(int jobId) async {
    final response = await dio.post('/api/SavedJobs/$jobId');

    return SavedJobModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> removeSavedJob(int jobId) async {
    await dio.delete('/api/SavedJobs/$jobId');
  }
}
