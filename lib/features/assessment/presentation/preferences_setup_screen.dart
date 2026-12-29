import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';

class PreferencesSetupScreen extends ConsumerStatefulWidget {
  const PreferencesSetupScreen({super.key});

  @override
  ConsumerState<PreferencesSetupScreen> createState() =>
      _PreferencesSetupScreenState();
}

class _PreferencesSetupScreenState
    extends ConsumerState<PreferencesSetupScreen> {
  final Set<String> _selectedObjectives = {'improve_vocabulary'};
  final Set<String> _selectedDifficulties = {};
  String _ageGroup = '18-24';
  String _proficiency = 'beginner';
  int _dailyMinutes = 15;
  bool _saving = false;
  String? _error;

  Future<void> _saveAndContinue() async {
    if (_selectedObjectives.isEmpty) {
      setState(() => _error = 'Please select at least one learning objective.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final lang = ref.read(authControllerProvider).preferredLanguage;
      await ref.read(authRepositoryProvider).savePreferences(
            ageGroup: _ageGroup,
            learningObjectives: _selectedObjectives.toList(),
            selfReportedProficiency: _proficiency,
            preferredLanguage: lang,
            dailyLearningMinutes: _dailyMinutes,
            communicationDifficulties: _selectedDifficulties.toList(),
          );
      if (mounted) {
        context.go('/assessment');
      }
    } catch (e) {
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = ref.watch(authControllerProvider).preferredLanguage;

    return Scaffold(
      appBar: AppBar(title: const Text('Personalize Your Learning')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tell us about your goals',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text('Preferred Explanation Language',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: AppConstants.supportedLanguages
                    .map(
                      (l) => ButtonSegment<String>(
                        value: l['code']!,
                        label: Text('${l['name']} (${l['nativeName']})'),
                      ),
                    )
                    .toList(),
                selected: {lang},
                onSelectionChanged: (val) => ref
                    .read(authControllerProvider.notifier)
                    .setPreferredLanguage(val.first),
              ),
              const SizedBox(height: 20),
              Text('Learning Objectives', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.learningObjectives.map((obj) {
                  final id = obj['id']!;
                  final selected = _selectedObjectives.contains(id);
                  return FilterChip(
                    selected: selected,
                    label: Text(lang == 'ta' ? obj['label_ta']! : obj['label']!),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedObjectives.add(id);
                        } else {
                          _selectedObjectives.remove(id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Current English Proficiency',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _proficiency,
                items: const [
                  DropdownMenuItem(value: 'beginner', child: Text('Beginner')),
                  DropdownMenuItem(
                      value: 'elementary', child: Text('Elementary')),
                  DropdownMenuItem(
                      value: 'intermediate', child: Text('Intermediate')),
                  DropdownMenuItem(value: 'advanced', child: Text('Advanced')),
                ],
                onChanged: (v) => setState(() => _proficiency = v ?? 'beginner'),
              ),
              const SizedBox(height: 20),
              Text('Age Group', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _ageGroup,
                items: const [
                  DropdownMenuItem(value: '13-17', child: Text('13–17')),
                  DropdownMenuItem(value: '18-24', child: Text('18–24')),
                  DropdownMenuItem(value: '25-34', child: Text('25–34')),
                  DropdownMenuItem(value: '35+', child: Text('35+')),
                ],
                onChanged: (v) => setState(() => _ageGroup = v ?? '18-24'),
              ),
              const SizedBox(height: 20),
              Text('Daily Learning Goal: $_dailyMinutes minutes',
                  style: theme.textTheme.titleSmall),
              Slider(
                value: _dailyMinutes.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '$_dailyMinutes min',
                onChanged: (v) => setState(() => _dailyMinutes = v.round()),
              ),
              const SizedBox(height: 12),
              Text('Main Communication Difficulties',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.communicationDifficulties.map((diff) {
                  final selected = _selectedDifficulties.contains(diff);
                  return FilterChip(
                    selected: selected,
                    label: Text(diff),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedDifficulties.add(diff);
                        } else {
                          _selectedDifficulties.remove(diff);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _saveAndContinue,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Continue to Level Check'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
