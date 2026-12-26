import '../../domain/entities/job_entity.dart';

class JobModel extends JobEntity {
  const JobModel({
    required super.id,
    required super.title,
    required super.company,
    required super.location,
    required super.type,
    required super.category,
    required super.experience,
    required super.description,
    super.salary,
    required super.createdAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'] as int,
      title: json['title'] as String,
      company: json['company'] as String,
      location: json['location'] as String,
      type: json['type'] as String,
      category: json['category'] as String,
      experience: json['experience'] as String,
      description: json['description'] as String,
      salary: json['salary'] != null
          ? (json['salary'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'location': location,
      'type': type,
      'category': category,
      'experience': experience,
      'description': description,
      'salary': salary,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
