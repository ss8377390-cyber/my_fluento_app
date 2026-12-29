class AppConstants {
  AppConstants._();

  static const String appName = 'FLUENTO';
  static const String tagline =
      'Learn Words. Speak Fluently. Communicate Confidently.';

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const String defaultProductionApiBaseUrl =
      'https://fluento-backend-1.onrender.com/api/v1';

  /// Override at build/run time with:
  /// --dart-define=API_BASE_URL=http://localhost:8000/api/v1
  /// Defaults to the published Render backend URL so any mobile device works out of the box.
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
    return defaultProductionApiBaseUrl;
  }

  static const Duration apiTimeout = Duration(seconds: 25);

  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
    {'code': 'ta', 'name': 'Tamil', 'nativeName': 'தமிழ்'},
  ];

  static const List<Map<String, String>> learningObjectives = [
    {
      'id': 'improve_vocabulary',
      'label': 'Improve Vocabulary',
      'label_ta': 'சொற்களஞ்சியத்தை வளர்க்க',
    },
    {
      'id': 'improve_pronunciation',
      'label': 'Improve Pronunciation',
      'label_ta': 'உச்சரிப்பை மேம்படுத்த',
    },
    {
      'id': 'prepare_for_interviews',
      'label': 'Prepare for Interviews',
      'label_ta': 'நேர்காணலுக்குத் தயாராக',
    },
    {
      'id': 'improve_daily_communication',
      'label': 'Improve Daily Communication',
      'label_ta': 'அன்றாட உரையாடலை மேம்படுத்த',
    },
    {
      'id': 'improve_professional_communication',
      'label': 'Improve Professional Communication',
      'label_ta': 'தொழில்முறை உரையாடலை மேம்படுத்த',
    },
  ];

  static const List<String> communicationDifficulties = [
    'Hesitation while speaking',
    'Pronouncing difficult words',
    'Limited vocabulary',
    'Grammar mistakes',
    'Interview nervousness',
    'Understanding fast speakers',
  ];
}
