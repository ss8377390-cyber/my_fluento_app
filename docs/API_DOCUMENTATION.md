# FLUENTO REST API Documentation

Base URL: `/api/v1` (Swagger UI available at `/docs`).
All protected endpoints require header:
`Authorization: Bearer <firebase_id_token>`

## Health
- `GET /health` — Service status check.

## Authentication (`/auth`)
- `POST /auth/register` — Sync new user profile & preferred language (`en` | `ta`) after Firebase signup.
- `POST /auth/login` — Verify token, update `last_login_at`, return user profile.
- `POST /auth/google` — Sync Google Sign-In profile to Firestore.
- `POST /auth/verify` — Return decoded token verification & `email_verified` status.

## Users & Onboarding (`/users`)
- `GET /users/me` — Fetch active user's profile.
- `PATCH /users/me` — Update display name, photo URL, preferred language, or level.
- `GET /users/me/preferences` — Fetch onboarding & learning preferences.
- `PUT /users/me/preferences` — Update learning objectives, daily minutes, difficulties, dark mode, audio speed.
- `GET /users/assessment/questions` — Fetch 10 initial assessment questions.
- `POST /users/assessment/submit` — Grade initial assessment and assign approximate learning level (with non-CEFR disclaimer).
- `DELETE /users/me` — Delete user Firestore data and Firebase Auth account.

## Vocabulary, Dictionary & SRS (`/vocabulary`, `/dictionary`)
- `GET /vocabulary/daily` — Get today's 10 assigned vocabulary words with learned/bookmark state.
- `GET /vocabulary/search?q=` & `GET /dictionary/search?q=` — Search English & Tamil meanings + record search history.
- `GET /dictionary/suggestions?q=` — Prefix/substring autocomplete suggestions.
- `GET /vocabulary/history` — Recent dictionary searches.
- `GET /vocabulary/bookmarks` — Saved and difficult words.
- `GET /vocabulary/{word_id}` — Full entry (IPA, meanings, examples, synonyms, antonyms, related words).
- `POST /vocabulary/bookmark` — Toggle bookmark / difficult flag.
- `POST /vocabulary/learn` — Mark word learned (+10 XP).
- `GET /vocabulary/srs/due` — Prioritized spaced-repetition queue & retention percentage.
- `POST /vocabulary/srs/review` — Record SM-2 review quality (`0..5`).
- `GET /dictionary/tts?text=&slow=` — Optional Google Cloud TTS MP3 synthesis.

## Speech, Pronunciation & One-Minute Speaking (`/speech`, `/pronunciation`)
- `GET /pronunciation/prompts` — Curated articulation practice words and sentences.
- `POST /speech/transcribe` — Multipart audio upload -> Google Cloud Speech-to-Text transcription.
- `POST /speech/pronunciation` — Multipart audio upload -> Firebase Storage + Azure AI Speech Pronunciation Assessment (word/phoneme accuracy, fluency, completeness, prosody).
- `GET /speech/history` — Historical pronunciation assessments & average score.
- `GET /speech/one-minute/topics` — Speaking challenge topics.
- `POST /speech/one-minute` — Multipart audio -> STT + WPM pace + Gemini grammar/expression analysis (+ optional Azure score).
- `GET /speech/one-minute/history` — Past 1-minute speaking attempts.

## AI Speaking Tutor (`/ai`)
- `GET /ai/modes` — List all 10 conversation modes.
- `POST /ai/chat` — Single-turn supportive English teacher chat.
- `POST /ai/conversation` — Context-aware multi-turn roleplay with gentle tips & better sentences.
- `POST /ai/feedback` — Post-conversation grammar corrections, vocabulary, and recommendations.

## Quizzes (`/quiz`)
- `GET /quiz/daily` — Generate randomized 8-question multi-type quiz.
- `POST /quiz/retry` — Build retry quiz for missed `question_ids`.
- `POST /quiz/submit` — Grade answers server-side, update SRS, award XP & badges.
- `GET /quiz/history` — Past quiz attempts.

## 30-Day Challenge (`/challenge`)
- `GET /challenge/30-days` — Full 30-day curriculum & completion state.
- `POST /challenge/complete` — Mark a challenge day completed and update streaks/badges.
- `GET /challenge/progress` — Comprehensive 30-day performance report.

## Progress & Notifications (`/progress`, `/notifications`)
- `GET /progress/dashboard` — Home dashboard summary.
- `GET /progress/analytics` — Separate metrics (retention %, quiz avg %, pronunciation avg %, speaking minutes, streak, XP).
- `GET /progress/weekly` & `GET /progress/monthly` — Activity series.
- `GET /progress/recommendations` — History-based learning recommendations.
- `GET /progress/achievements` — Achievement badges & unlock status.
- `GET /notifications/preferences` & `PUT /notifications/preferences` — Notification category toggles & reminder time.
- `POST /notifications/token` — Register device FCM token.
- `POST /notifications/test` — Send test FCM push notification.
