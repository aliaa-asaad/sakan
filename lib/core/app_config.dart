enum Flavor { dev, prod }

class AppConfig {
  static Flavor flavor = Flavor.prod;

  static bool get isDev => flavor == Flavor.dev;
  static bool get isProd => flavor == Flavor.prod;

  static String get appName => 'سكن';
  static String get appVersion => '1.0.0';

  // Firebase collection names
  static const String usersCollection = 'users';
  static const String applicantsCollection = 'applicants';
  static const String coursesCollection = 'courses';
  static const String statsCollection = 'stats';

  // Pagination
  static const int pageSize = 20;
  static const int batchSize = 499; // Firestore batch limit

  // Admin role
  static const String adminRole = 'admin';
  static const String userRole = 'user';
}
