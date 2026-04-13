import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reel_flow/features/video_feed/presentation/widgets/heart_burst_animation.dart';

void main() {
  testWidgets('HeartBurstAnimation renders heart icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HeartBurstAnimation(),
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('HeartBurstAnimation completes animation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HeartBurstAnimation(),
        ),
      ),
    );

    // Fast forward through the animation
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Should still be in the tree (parent controls visibility)
    expect(find.byType(HeartBurstAnimation), findsOneWidget);
  });
}
