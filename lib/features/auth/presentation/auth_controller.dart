import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/auth_repository.dart';
import '../domain/user_models.dart';

enum AuthStatus {
  initial,
  onboarding,
  unauthenticated,
  needsPreferences,
  authenticated,
}

class AuthState {
  final AuthStatus status;
  final UserProfile? user;
  final bool isLoading;
  final String? errorMessage;
  final String preferredLanguage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.preferredLanguage = 'en',
  });

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool? isLoading,
    String? errorMessage,
    String? preferredLanguage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  static const _seenOnboardingKey = 'fluento_seen_onboarding';
  static const _langKey = 'fluento_preferred_lang';

  AuthController(this._repo) : super(const AuthState()) {
    initializeSession();
  }

  Future<void> initializeSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_langKey) ?? 'en';
    final seenOnboarding = prefs.getBool(_seenOnboardingKey) ?? false;

    final hasToken = await _repo.hasSavedToken();
    if (!hasToken) {
      state = state.copyWith(
        status: seenOnboarding
            ? AuthStatus.unauthenticated
            : AuthStatus.onboarding,
        preferredLanguage: savedLang,
      );
      return;
    }

    try {
      final profile = await _repo.fetchCurrentProfile();
      state = state.copyWith(
        status: profile.assessmentCompleted
            ? AuthStatus.authenticated
            : AuthStatus.needsPreferences,
        user: profile,
        preferredLanguage: profile.preferredLanguage,
      );
    } catch (_) {
      await _repo.signOut();
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        preferredLanguage: savedLang,
      );
    }
  }

  Future<void> setPreferredLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, langCode);
    state = state.copyWith(preferredLanguage: langCode);
  }

  Future<void> completeIntroOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenOnboardingKey, true);
    state = state.copyWith(status: AuthStatus.unauthenticated);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _repo.registerWithEmail(
        name: name,
        email: email,
        password: password,
        preferredLanguage: state.preferredLanguage,
      );
      state = state.copyWith(
        isLoading: false,
        user: profile,
        preferredLanguage: profile.preferredLanguage,
        status: AuthStatus.needsPreferences,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _repo.signInWithEmail(
        email: email,
        password: password,
      );
      state = state.copyWith(
        isLoading: false,
        user: profile,
        preferredLanguage: profile.preferredLanguage,
        status: profile.assessmentCompleted
            ? AuthStatus.authenticated
            : AuthStatus.needsPreferences,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> refreshProfileAndEnterHome() async {
    final profile = await _repo.fetchCurrentProfile();
    state = state.copyWith(
      user: profile,
      preferredLanguage: profile.preferredLanguage,
      status: AuthStatus.authenticated,
    );
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      user: null,
      errorMessage: null,
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
