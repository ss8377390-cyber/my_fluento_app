# Firebase Setup & Security Rules Guide

## 1. Enable Firebase Services
In the Firebase Console for your project:
1. **Authentication**: Enable **Email/Password** and **Google** sign-in providers.
2. **Cloud Firestore**: Create a Firestore database in production mode.
3. **Firebase Storage**: Initialize the default Storage bucket.
4. **Cloud Messaging (FCM)**: Enable FCM for Android/iOS push notifications.

## 2. Firestore Collections Used by FLUENTO
- `users` — User profiles, XP, streak, learning level, preferred language.
- `user_preferences` — Onboarding goals, daily minutes, difficulties, audio speed, dark mode.
- `vocabulary` — Verified English–Tamil dictionary entries.
- `daily_vocabulary` — Daily 10 words assigned per user/date.
- `bookmarks` — Saved words, difficult flags, and SM-2 spaced repetition state.
- `search_history` — User dictionary search history.
- `quiz_questions` — Generated quizzes with server-side answer keys.
- `quiz_attempts` — Graded quiz attempts and missed question IDs.
- `speaking_sessions` — AI Tutor conversations and 1-minute speaking analyses.
- `pronunciation_results` — Azure pronunciation scores and phoneme breakdowns.
- `learning_progress` — Daily activity counters.
- `daily_streaks` — Streak continuity and longest streak.
- `achievements` — Unlocked gamification badges.
- `challenge_progress` — 30-day fluency challenge progress.
- `notification_preferences` — FCM tokens and reminder category preferences.

## 3. Deploy Security Rules & Indexes
Using Firebase CLI from the project root:
```powershell
firebase deploy --only firestore:rules,firestore:indexes,storage
```
Rules files are located at:
- `firebase/firestore.rules`
- `firebase/firestore.indexes.json`
- `firebase/storage.rules`
