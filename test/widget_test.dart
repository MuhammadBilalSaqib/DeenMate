import 'package:flutter_test/flutter_test.dart';
import 'package:deenmate1/main.dart';

void main() {
  group('DeenMate App Tests', () {
    testWidgets('App should build without errors', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const DeenMateApp());

      // Verify that the app builds
      expect(find.byType(DeenMateApp), findsOneWidget);
    });

    testWidgets('Splash screen should display', (WidgetTester tester) async {
      await tester.pumpWidget(const DeenMateApp());
      await tester.pump();

      // Should show splash screen initially
      expect(find.text('DeenMate'), findsWidgets);
    });
  });
}
