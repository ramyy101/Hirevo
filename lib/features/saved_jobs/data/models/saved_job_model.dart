import '../../../job_details/data/models/job_model.dart';

class SavedJobModel {
  final int id;
  final int jobId;
  final DateTime createdAt;
  final JobModel? job;

  const SavedJobModel({
    required this.id,
    required this.jobId,
    required this.createdAt,
    this.job,
  });

  factory SavedJobModel.fromJson(Map<String, dynamic> json) {
    return SavedJobModel(
      id: json['id'] as int,
      jobId: json['jobId'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      job: json['job'] != null
          ? JobModel.fromJson(json['job'] as Map<String, dynamic>)
          : null,
    );
  }
}
