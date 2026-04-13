import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:reel_flow/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('ReelFlow Integration Tests', () {
    testWidgets('App launches and shows video feed', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // App bar title should be visible
      expect(find.text('ReelFlow'), findsOneWidget);
    });

    testWidgets('Bottom navigation navigates to Gallery', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Tap Gallery tab
      await tester.tap(find.byIcon(Icons.grid_view_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Gallery'), findsOneWidget);
    });

    testWidgets('Bottom navigation navigates to Explore', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      await tester.tap(find.byIcon(Icons.explore_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('Bottom navigation navigates to Settings', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
    });
  });
}
