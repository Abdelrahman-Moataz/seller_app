// The seller app with nobody signed in: it must ask for a sign-in, not paint
// an empty screen.

import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no vendor signed in: the dashboard asks for a sign-in',
      (WidgetTester tester) async {
    StoreApi.uid = () => null;

    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Sign in first'), findsOneWidget);
  });
}
