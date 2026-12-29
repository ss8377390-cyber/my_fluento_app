import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../profile/presentation/profile_settings_screen.dart';
import '../../progress/presentation/progress_analytics_screen.dart';
import '../../vocabulary/presentation/vocabulary_hub_screen.dart';
import 'home_dashboard_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final pages = [
      HomeDashboardScreen(
        onSwitchTab: (idx) => setState(() => _selectedIndex = idx),
      ),
      const VocabularyHubScreen(),
      // Practice Tab
      SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Speaking & Articulation Practice',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.mic_rounded),
                title: const Text('Pronunciation & Phoneme Practice',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text(
                    'Record words & sentences for real Azure phoneme feedback'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/pronunciation'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.history_rounded),
                title: const Text('Pronunciation Assessment History',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle:
                    const Text('Compare your articulation scores over time'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/pronunciation/history'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.smart_toy_rounded),
                title: const Text('AI Speaking Tutor',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text(
                    '10 interactive modes: Interviews, office meetings & daily chat'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/ai-tutor'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_rounded),
                title: const Text('One-Minute Speaking Challenge',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text(
                    '60-second timed speech with grammar & fluency feedback'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/one-minute-speaking'),
              ),
            ),
          ],
        ),
      ),
      const ProgressAnalyticsScreen(),
      const ProfileSettingsScreen(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Vocabulary',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
