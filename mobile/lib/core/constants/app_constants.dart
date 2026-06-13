class AppConstants {
  // API
  static const String baseUrl = 'http://your-domain.com/api/v1';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String languageKey = 'app_language';
  static const String onboardingKey = 'onboarding_done';

  // Exam
  static const int mockExamQuestions = 20;
  static const int mockExamTimeMinutes = 20;
  static const double passThreshold = 85.0;

  // Languages
  static const List<Map<String, String>> languages = [
    {'code': 'uz', 'name': "O'zbek"},
    {'code': 'ru', 'name': 'Русский'},
  ];

  // Uzbekistan regions
  static const List<String> regions = [
    'Toshkent shahri',
    'Toshkent viloyati',
    'Samarqand',
    'Buxoro',
    'Namangan',
    'Andijon',
    'Farg\'ona',
    'Qashqadaryo',
    'Surxondaryo',
    'Xorazm',
    'Navoiy',
    'Jizzax',
    'Sirdaryo',
    'Qoraqalpog\'iston',
  ];
}
