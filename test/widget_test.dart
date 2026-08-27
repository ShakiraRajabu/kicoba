// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kicoba_mobile/main.dart';

void main() {
  testWidgets('Landing page renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DigitalVicobaApp());

    // Verify that the landing page title is displayed.
    expect(find.text('DIGITAL VICOBA'), findsWidgets);

    // Verify that the Login button is present.
    expect(find.text('Login'), findsOneWidget);

    // Verify that the Get Started button is present.
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Login button navigates to LoginPage', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DigitalVicobaApp());

    // Tap the Login button.
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Verify that the LoginPage is shown.
    expect(find.text('Email or Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  Future<void> loginAsAdmin(WidgetTester tester) async {
    // Navigate to the LoginPage.
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Enter valid credentials.
    await tester.enterText(
        find.byType(TextFormField).at(0), 'admin@vicoba.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');

    // Tap the Login button.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Admin dashboard renders desktop layout with sidebar and footer on wide screens',
    (WidgetTester tester) async {
      // Simulate a desktop-sized window.
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const DigitalVicobaApp());
      await loginAsAdmin(tester);

      // Verify that the Admin Header is visible (page title).
      expect(find.text('Dashboard'), findsWidgets);

      // Verify that the permanent Admin Sidebar is visible on desktop.
      expect(find.text('NAVIGATION'), findsOneWidget);
      expect(find.text('Dashboards'), findsOneWidget);
      expect(find.text('User Management'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);

      // Verify that the Admin Footer is visible on desktop.
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsOneWidget);

      // Verify that the Dashboard content renders its sections.
      expect(find.text('Financial Overview'), findsOneWidget);
      expect(find.text('Active Loans'), findsWidgets);
      expect(find.text('Account Balances'), findsOneWidget);
      expect(find.text('Recent Transactions'), findsOneWidget);
    },
  );

  testWidgets(
    'Admin dashboard adapts to mobile: bottom nav, drawer navigation, no overflow',
    (WidgetTester tester) async {
      // Simulate a phone-sized screen.
      tester.view.physicalSize = const Size(400, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const DigitalVicobaApp());
      await loginAsAdmin(tester);

      // On mobile the permanent sidebar must be hidden...
      expect(find.text('NAVIGATION'), findsNothing);

      // ...and the bottom navigation bar must be shown instead.
      expect(find.text('More'), findsOneWidget);

      // Dashboard content renders without overflow errors (pumpAndSettle
      // above would have thrown if any RenderFlex had overflowed).
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Active Loans'), findsWidgets);

      // The sidebar is reachable through the header menu button (drawer).
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('NAVIGATION'), findsOneWidget);
      // "Loan Management" appears both in the drawer and in the bottom nav.
      expect(find.text('Loan Management'), findsWidgets);

      // Selecting an item closes the drawer again.
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Dashboards'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('NAVIGATION'), findsNothing);

      // Scrolling through the whole dashboard must not throw overflow
      // exceptions anywhere.
      await tester.dragFrom(const Offset(200, 400), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(200, 400), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(200, 400), const Offset(0, -600));
      await tester.pumpAndSettle();
    },
  );
}