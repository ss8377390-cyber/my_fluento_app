# FLUENTO Application Testing Checklist

## Automated Verification
- **Backend (`pytest`)**: `cd backend; .\.venv\Scripts\python -m pytest -v`
- **Flutter Analysis**: `dart analyze lib test`
- **Flutter Unit/Widget Tests**: `flutter test`

## End-to-End Manual Testing (Android Emulator/Device & iOS Simulator/Device)

### Phase 1: Auth & Onboarding
- [ ] Splash screen transitions cleanly to Onboarding on first launch.
- [ ] Language selector switches between English (`en`) and Tamil (`ta`).
- [ ] Email registration sends verification email and blocks main app until verified.
- [ ] Google Sign-In authenticates and creates/syncs Firestore profile.
- [ ] Forgot Password sends reset link with clear feedback.
- [ ] Preferences & 10-question Level Assessment assign level with non-CEFR disclaimer.

### Phase 2: Dashboard, Dictionary & Audio
- [ ] Home Dashboard displays streak, total learned words, pronunciation average, and weekly chart.
- [ ] Today's 10 Words cards display English meaning, Tamil meaning, IPA, and examples.
- [ ] Listen and Slow Playback buttons play audio with animated visual feedback.
- [ ] Dictionary search shows suggestions, records search history, and opens Word Details.
- [ ] Bookmarking and Marking as Learned persist across restarts.

### Phase 3: Voice Recording & Pronunciation
- [ ] Microphone permission is requested only when tapping Record.
- [ ] Privacy disclosure is visible before recording.
- [ ] Voice recording uploads to `/speech/pronunciation` and returns real Azure word/phoneme feedback and capability note.
- [ ] Assessment history lists past attempts for comparison.

### Phase 4: AI Tutor & 1-Minute Speaking
- [ ] All 10 conversation modes start with roleplay starter prompts.
- [ ] Text and voice turns receive context-aware responses + non-intrusive tips.
- [ ] Finish button returns grammar corrections, better sentences, and new vocabulary.
- [ ] One-Minute Speaking Challenge runs 60-second countdown, transcribes via STT, and displays WPM, grammar tips, and history.

### Phase 5: Quizzes, SRS & 30-Day Challenge
- [ ] Daily Quiz supports MCQ, synonyms, antonyms, fill-in-the-blank, and audio questions.
- [ ] Incorrect questions can be retried immediately.
- [ ] Spaced Repetition queue prioritizes difficult/forgotten words and updates intervals.
- [ ] 30-Day Challenge tracks daily completion, weekly milestones, and final report.

### Phase 6: Progress, Notifications & Settings
- [ ] Progress Analytics displays separate metrics for Retention %, Quiz Avg %, and Pronunciation Avg %.
- [ ] Weekly / Monthly interactive bar chart updates on tap.
- [ ] Dark Mode toggle switches theme immediately and persists.
- [ ] FCM notification preferences and device token save cleanly.
- [ ] Delete Account removes Firestore data and Firebase Auth account after confirmation.
