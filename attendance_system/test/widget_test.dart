import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:attendance_system/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AttendanceSystemApp());
    await tester.pump(const Duration(seconds: 1));

    // Verify that the login screen title or username input appears
    expect(find.text('Sign In'), findsOneWidget);
  });
}
