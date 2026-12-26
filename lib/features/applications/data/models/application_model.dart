import 'dart:io';

class ApplicationModel {
  final int? id;
  final int jobId;

  final String firstName;
  final String lastName;
  final String countryCode;
  final String phone;
  final String email;
  final String coverLetter;

  // PDF file selected by the user
  final File cvFile;

  // URL returned by backend after uploading the PDF
  final String? cvUrl;

  final String? linkedInUrl;
  final String yearsOfExperience;
  final String currentLocation;
  final double expectedSalary;
  final String currency;
  final String availability;
  final String workAuthorization;
  final String? status;
  final DateTime? createdAt;

  const ApplicationModel({
    this.id,
    required this.jobId,
    required this.firstName,
    required this.lastName,
    required this.countryCode,
    required this.phone,
    required this.email,
    required this.coverLetter,
    required this.cvFile,
    this.cvUrl,
    this.linkedInUrl,
    required this.yearsOfExperience,
    required this.currentLocation,
    required this.expectedSalary,
    required this.currency,
    required this.availability,
    required this.workAuthorization,
    this.status,
    this.createdAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'],
      jobId: json['jobId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      countryCode: json['countryCode'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      coverLetter: json['coverLetter'] ?? '',

      // When reading an existing application from API,
      // there is no local File anymore.
      // We use an empty File because cvFile is required.
      cvFile: File(''),

      cvUrl: json['cvUrl'],

      linkedInUrl: json['linkedInUrl'],
      yearsOfExperience: json['yearsOfExperience'] ?? '',
      currentLocation: json['currentLocation'] ?? '',
      expectedSalary: (json['expectedSalary'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] ?? '',
      availability: json['availability'] ?? '',
      workAuthorization: json['workAuthorization'] ?? '',
      status: json['status'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'firstName': firstName,
      'lastName': lastName,
      'countryCode': countryCode,
      'phone': phone,
      'email': email,
      'coverLetter': coverLetter,
      'cvUrl': cvUrl,
      'linkedInUrl': linkedInUrl,
      'yearsOfExperience': yearsOfExperience,
      'currentLocation': currentLocation,
      'expectedSalary': expectedSalary,
      'currency': currency,
      'availability': availability,
      'workAuthorization': workAuthorization,
    };
  }
}
