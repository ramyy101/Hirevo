class JobEntity {
  final int id;
  final String title;
  final String company;
  final String location;
  final String type;
  final String category;
  final String experience;
  final String description;
  final double? salary;
  final DateTime createdAt;

  const JobEntity({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.category,
    required this.experience,
    required this.description,
    this.salary,
    required this.createdAt,
  });
}
