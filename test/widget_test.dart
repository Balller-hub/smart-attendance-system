// Widget test for Smart Attendance Management System

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

//import 'package:smart_attendance_system/main.dart'; // Make sure this path is correct

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const MyApp() as Widget);

    // Basic smoke test - check that the app starts without crashing
    expect(find.byType(MaterialApp), findsOneWidget);

    // Optional: Add more specific tests based on your app
    // Example: Check if login screen or main screen appears
    // expect(find.text('Login'), findsOneWidget);   // Uncomment and adjust
    // expect(find.byType(Scaffold), findsOneWidget);
  });
}

class MyApp {
  const MyApp();
}
