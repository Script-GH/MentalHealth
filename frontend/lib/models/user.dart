class AppUser {
  final int id;
  final String name;
  final String email;
  final bool onboardingComplete;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.onboardingComplete,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['id'],
    name: j['name'],
    email: j['email'],
    onboardingComplete: j['onboarding_complete'] ?? false,
  );
}
