import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fluento/core/theme/app_theme.dart';
import 'package:fluento/main.dart';
import 'package:fluento/shared/widgets/fluento_mascot.dart';

void main() {
  testWidgets('FluentoMascot renders with optional speech bubble',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: FluentoMascot(
              message: 'Hello FLUENTO!',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Hello FLUENTO!'), findsOneWidget);
    expect(find.byType(FluentoMascot), findsOneWidget);
  });

  testWidgets('FluentoApp boots cleanly without crashing when Firebase is unconfigured',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: FluentoApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
