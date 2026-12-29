import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../progress/data/progress_repository.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState
    extends ConsumerState<ProfileSettingsScreen> {
  Future<void> _editNameDialog(String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Display Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && saved.isNotEmpty) {
      await ref
          .read(progressRepositoryProvider)
          .updateUserProfile(displayName: saved);
      await ref.read(authControllerProvider.notifier).initializeSession();
    }
  }

  Future<void> _syncReminders() async {
    try {
      await ref
          .read(progressRepositoryProvider)
          .updateNotificationPrefs({'daily_vocabulary': true});
      ref.invalidate(notificationPrefsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Daily learning reminders saved.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This permanently deletes your profile, progress, and private voice recordings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(progressRepositoryProvider).deleteAccount();
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final themeMode = ref.watch(themeModeProvider);
    final notifAsync = ref.watch(notificationPrefsProvider);
    final theme = Theme.of(context);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            theme.brightness == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  (user?.displayName ?? 'F')[0].toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              title: Text(
                user?.displayName ?? 'Learner',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${user?.email ?? ''}\nLevel: ${(user?.learningLevel ?? 'beginner').toUpperCase()}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _editNameDialog(user?.displayName ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Language & Appearance
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: const Text('Explanation Language'),
                  subtitle: Text(
                    authState.preferredLanguage == 'ta'
                        ? 'Tamil (தமிழ்) + English'
                        : 'English',
                  ),
                  trailing: DropdownButton<String>(
                    value: authState.preferredLanguage,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.supportedLanguages
                        .map(
                          (l) => DropdownMenuItem(
                            value: l['code']!,
                            child: Text(l['nativeName']!),
                          ),
                        )
                        .toList(),
                    onChanged: (val) async {
                      if (val == null) return;
                      await ref
                          .read(authControllerProvider.notifier)
                          .setPreferredLanguage(val);
                      await ref
                          .read(progressRepositoryProvider)
                          .updateUserProfile(preferredLanguage: val);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: const Text('Dark Mode'),
                  value: isDark,
                  onChanged: (val) =>
                      ref.read(themeModeProvider.notifier).setDarkMode(val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notifications
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.notifications_active_rounded),
                    title: const Text('Learning Reminders',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    trailing: TextButton(
                      onPressed: _syncReminders,
                      child: const Text('Save'),
                    ),
                  ),
                  notifAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (np) => Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Daily Vocabulary'),
                          value: np.dailyVocabulary,
                          onChanged: (v) async {
                            await ref
                                .read(progressRepositoryProvider)
                                .updateNotificationPrefs({'daily_vocabulary': v});
                            ref.invalidate(notificationPrefsProvider);
                          },
                        ),
                        SwitchListTile(
                          title: const Text('Speaking Practice Reminders'),
                          value: np.speakingReminders,
                          onChanged: (v) async {
                            await ref
                                .read(progressRepositoryProvider)
                                .updateNotificationPrefs(
                                    {'speaking_reminders': v});
                            ref.invalidate(notificationPrefsProvider);
                          },
                        ),
                        SwitchListTile(
                          title: const Text('Spaced Repetition Revisions'),
                          value: np.revisionReminders,
                          onChanged: (v) async {
                            await ref
                                .read(progressRepositoryProvider)
                                .updateNotificationPrefs(
                                    {'revision_reminders': v});
                            ref.invalidate(notificationPrefsProvider);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Privacy & Account Management
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.privacy_tip_outlined),
                  title: Text('Privacy & Voice Data Policy'),
                  subtitle: Text(
                    'Voice recordings are stored privately under your account and never shared with other learners.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign Out'),
                  onTap: () =>
                      ref.read(authControllerProvider.notifier).signOut(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: AppColors.error),
                  title: const Text(
                    'Delete Account',
                    style: TextStyle(
                        color: AppColors.error, fontWeight: FontWeight.w700),
                  ),
                  onTap: _confirmDeleteAccount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
