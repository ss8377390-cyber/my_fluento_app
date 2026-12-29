import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/fluento_mascot.dart';
import 'auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _slides = const [
    {
      'title': 'Build Strong Vocabulary',
      'title_ta': 'வலுவான சொற்களஞ்சியத்தை உருவாக்குங்கள்',
      'desc':
          'Learn 10 practical English words every day with simple English & Tamil explanations and real-life examples.',
      'mascot': 'Hi! I am Lumi, your daily English companion.',
    },
    {
      'title': 'Master Clear Pronunciation',
      'title_ta': 'தெளிவான உச்சரிப்பைக் கற்றுக்கொள்ளுங்கள்',
      'desc':
          'Listen to native-quality audio, record your voice, and get real phoneme-level articulation feedback.',
      'mascot': 'Speak aloud—every sound counts!',
    },
    {
      'title': 'Speak With AI Confidence',
      'title_ta': 'AI துணையுடன் தன்னம்பிக்கையாகப் பேசுங்கள்',
      'desc':
          'Practice interviews, office meetings, and daily conversations with your supportive AI speaking tutor.',
      'mascot': 'Ready to start your fluency journey?',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final selectedLang = authState.preferredLanguage;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Explanation language toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<String>(
                    segments: AppConstants.supportedLanguages
                        .map(
                          (lang) => ButtonSegment<String>(
                            value: lang['code']!,
                            label: Text(lang['nativeName']!),
                          ),
                        )
                        .toList(),
                    selected: {selectedLang},
                    onSelectionChanged: (val) {
                      ref
                          .read(authControllerProvider.notifier)
                          .setPreferredLanguage(val.first);
                    },
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FluentoMascot(
                          size: 130,
                          message: slide['mascot'],
                        ),
                        const SizedBox(height: 32),
                        Text(
                          selectedLang == 'ta'
                              ? slide['title_ta']!
                              : slide['title']!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide['desc']!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Page dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (idx) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == idx ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == idx
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_currentPage < _slides.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  } else {
                    ref
                        .read(authControllerProvider.notifier)
                        .completeIntroOnboarding();
                  }
                },
                child: Text(
                  _currentPage < _slides.length - 1 ? 'Next' : 'Get Started',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
