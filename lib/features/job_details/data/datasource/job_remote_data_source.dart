import 'package:dio/dio.dart';

import '../models/job_model.dart';

class JobRemoteDataSource {
  final Dio dio;

  JobRemoteDataSource(this.dio);

  Future<List<JobModel>> getJobs() async {
    final response = await dio.get('/api/jobs');

    final data = response.data as List;

    return data
        .map((json) => JobModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<JobModel>> searchJobs({
    String? query,
    String? location,
    String? type,
    String? category,
    String? experience,
  }) async {
    final response = await dio.get(
      '/api/jobs/search',
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim(),
        if (experience != null && experience.trim().isNotEmpty)
          'experience': experience.trim(),
      },
    );

    final data = response.data as List;

    return data
        .map((json) => JobModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<JobModel> getJobById(int id) async {
    final response = await dio.get('/api/jobs/$id');

    return JobModel.fromJson(response.data as Map<String, dynamic>);
  }
}
