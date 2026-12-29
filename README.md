# FLUENTO – AI-Powered English Learning & Articulation Mobile Application

> **"Learn Words. Speak Fluently. Communicate Confidently."**

FLUENTO is a cross-platform Flutter (Android, iOS, Web & Desktop) and FastAPI application designed to help students, job seekers, and working professionals build English vocabulary, pronunciation accuracy, speaking confidence, and communication skills with bilingual **English & Tamil** explanations.

---

## Architecture Overview

- **Frontend (`lib/`)**: Flutter (Material 3 Light & Dark themes), Riverpod state management, GoRouter navigation, Dio HTTP client with persistent JWT Bearer authorization, `flutter_tts` + `just_audio` pronunciation playback, and `record` microphone capture.
- **Backend (`backend/`)**: Modular Python FastAPI with Pydantic validation, **SQLite persistence (`fluento.db`)**, **PBKDF2 password hashing + JWT authentication (`PyJWT`)**, local audio storage (`backend/storage/`), and optional integrations for Google Gemini, Google Cloud Speech-to-Text/TTS, and Azure AI Speech Pronunciation Assessment.

---

## Quick Start (Runs Immediately — No Firebase Setup Required)

### 1. Start the FastAPI Backend
```powershell
cd c:\development\fluento\backend
.\.venv\Scripts\uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
- Optional AI/Speech keys: copy [backend/.env.example](backend/.env.example) to `backend/.env` and set `GEMINI_API_KEY`, `GOOGLE_APPLICATION_CREDENTIALS`, and `AZURE_SPEECH_KEY` / `AZURE_SPEECH_REGION`.
- Swagger API Docs: `http://localhost:8000/docs`

### 2. Run the Flutter App
Open a second terminal:
```powershell
cd c:\development\fluento
flutter pub get
flutter run
```
The app automatically connects to `http://10.0.2.2:8000/api/v1` on Android Emulator and `http://localhost:8000/api/v1` on Web/iOS/Windows/macOS.
For a physical phone on Wi-Fi, pass your PC's LAN IP:
```powershell
flutter run --dart-define=API_BASE_URL=http://<YOUR-PC-IP>:8000/api/v1
```

---

## Automated Tests
- **Backend (`pytest`)**: `cd backend; .\.venv\Scripts\python -m pytest -v`
- **Flutter Analysis & Tests**: `dart analyze lib test; flutter test`
