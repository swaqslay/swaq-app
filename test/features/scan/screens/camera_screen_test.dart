import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:swaq_app/core/network/api_client.dart';
import 'package:swaq_app/features/scan/providers/scan_provider.dart';
import 'package:swaq_app/features/scan/screens/camera_screen.dart';
import 'package:swaq_app/shared/models/meal_model.dart';

void main() {
  testWidgets(
    'Camera screen shows inline scan progress during submitting state',
    (WidgetTester tester) async {
      final notifier = TestScanNotifier(
        initialState: const ScanState(status: ScanStatus.submitting),
        preserveStateOnReset: true,
      );

      await tester.pumpWidget(_buildApp(notifier));
      await tester.pump();

      expect(find.text('Analyzing your Lunch'), findsOneWidget);
      expect(find.text('Upload image'), findsOneWidget);
      expect(find.text('Detect food items'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Camera screen navigates to results on success', (
    WidgetTester tester,
  ) async {
    final notifier = TestScanNotifier(preserveStateOnReset: true);

    await tester.pumpWidget(_buildApp(notifier));
    await tester.pump();

    notifier.emitState(
      ScanState(status: ScanStatus.success, meal: _sampleMeal()),
    );

    await tester.pumpAndSettle();

    expect(find.text('Results Page'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Camera screen shows snackbar on error', (
    WidgetTester tester,
  ) async {
    final notifier = TestScanNotifier(preserveStateOnReset: true);

    await tester.pumpWidget(_buildApp(notifier));
    await tester.pump();

    notifier.emitState(
      const ScanState(
        status: ScanStatus.error,
        error: 'Could not identify any food items in the image.',
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.text('Could not identify any food items in the image.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}

Widget _buildApp(TestScanNotifier notifier) {
  final router = GoRouter(
    initialLocation: '/scan',
    routes: [
      GoRoute(path: '/scan', builder: (context, state) => const CameraScreen()),
      GoRoute(
        path: '/scan/results',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Results Page'))),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Home Page'))),
      ),
    ],
  );

  return ProviderScope(
    overrides: [scanProvider.overrideWith((ref) => notifier)],
    child: MaterialApp.router(routerConfig: router),
  );
}

class TestScanNotifier extends ScanNotifier {
  TestScanNotifier({
    ScanState initialState = const ScanState(),
    this.preserveStateOnReset = false,
  }) : super(ApiClient(), hydrateOnInit: false) {
    state = initialState;
  }

  final bool preserveStateOnReset;

  void emitState(ScanState nextState) {
    state = nextState;
  }

  @override
  Future<void> scan(File imageFile) async {}

  @override
  void reset() {
    if (preserveStateOnReset) {
      return;
    }
    super.reset();
  }

  @override
  void cancelScan({bool resetState = false}) {
    if (preserveStateOnReset) {
      return;
    }
    super.cancelScan(resetState: resetState);
  }
}

MealModel _sampleMeal() {
  return MealModel(
    id: 'meal-456',
    userId: 'user-123',
    mealType: 'lunch',
    totalCalories: 450.5,
    totalProteinG: 25,
    totalCarbsG: 45,
    totalFatG: 15,
    totalFiberG: 3.5,
    aiProvider: 'gemini',
    aiModel: 'gemini-2.0-flash',
    aiConfidenceAvg: 0.92,
    isManuallyEdited: false,
    createdAt: DateTime.utc(2026, 3, 6, 12, 30),
    foodItems: const [],
    imageUrl: 'https://example.com/meal.jpg',
  );
}
