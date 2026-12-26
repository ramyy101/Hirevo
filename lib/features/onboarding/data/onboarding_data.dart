class OnboardingData {
  final String image;
  final String title;
  final String subtitle;

  const OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  static const List<OnboardingData> pages = [
    OnboardingData(
      image: 'assets/images/onboarding1.png',
      title: 'Find Your Dream Job',
      subtitle:
          'Discover job opportunities that match your skills and career goals.',
    ),
    OnboardingData(
      image: 'assets/images/onboarding2.png',
      title: 'Apply With Ease',
      subtitle: 'Find the right opportunities and apply for jobs with ease.',
    ),
    OnboardingData(
      image: 'assets/images/onboarding3.png',
      title: 'Start Your Career',
      subtitle: 'Take the next step toward building the career you want.',
    ),
  ];
}
