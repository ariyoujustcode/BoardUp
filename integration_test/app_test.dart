import 'package:commit_crew_project/Views/navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('Verify navbar shows up', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AppNavigationBar()));

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('Navbar')), findsOneWidget);
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    });
  });
}
