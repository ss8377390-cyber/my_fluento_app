/// Extensible localization strings for explanation & UI text.
/// Currently supports English ('en') and Tamil ('ta').
class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'welcome_title': 'Welcome to FLUENTO',
      'tagline': 'Learn Words. Speak Fluently. Communicate Confidently.',
      'get_started': 'Get Started',
      'sign_in': 'Sign In',
      'create_account': 'Create Account',
      'continue_google': 'Continue with Google',
      'forgot_password': 'Forgot Password?',
      'verify_email_title': 'Verify Your Email',
      'verify_email_desc':
          'We sent a verification link to your email address. Please verify to continue.',
      'assessment_title': 'Quick Level Check',
      'assessment_disclaimer':
          'Note: This is an approximate FLUENTO learning level to personalize your lessons—not an official CEFR certification.',
    },
    'ta': {
      'welcome_title': 'FLUENTO-க்கு நல்வரவு',
      'tagline': 'சொற்களைக் கற்கவும். சரளமாகப் பேசவும். தன்னம்பிக்கையுடன் உரையாடவும்.',
      'get_started': 'தொடங்கவும்',
      'sign_in': 'உள்நுழையவும்',
      'create_account': 'கணக்கை உருவாக்கவும்',
      'continue_google': 'Google மூலம் தொடரவும்',
      'forgot_password': 'கடவுச்சொல் மறந்துவிட்டதா?',
      'verify_email_title': 'மின்னஞ்சலை உறுதிப்படுத்தவும்',
      'verify_email_desc':
          'உங்கள் மின்னஞ்சலுக்கு உறுதிப்படுத்தல் இணைப்பை அனுப்பியுள்ளோம்.',
      'assessment_title': 'விரைவு நிலை மதிப்பீடு',
      'assessment_disclaimer':
          'குறிப்பு: இது உங்கள் பாடங்களைத் தனிப்பயனாக்க உதவும் தோராயமான FLUENTO கற்றல் நிலை மட்டுமே; அதிகாரப்பூர்வ CEFR சான்றிதழ் அல்ல.',
    },
  };

  static String get(String key, {String lang = 'en'}) {
    return _values[lang]?[key] ?? _values['en']?[key] ?? key;
  }
}
