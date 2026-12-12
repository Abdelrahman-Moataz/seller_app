// The seller app right after signing in: the dashboard must paint.
//
// Same shape as the buyer app's first-launch test, because a release APK that
// builds but paints nothing is the failure we are guarding against.

import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/views/home_screen/home.dart';
import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    StoreApi.uid = () => 'vendor-1';
    StoreApi.products =
        (String uid) => Stream<List<Map<String, dynamic>>>.value(
              <Map<String, dynamic>>[],
            );
    StoreApi.orders = (String uid) => Stream<List<Map<String, dynamic>>>.value(
          <Map<String, dynamic>>[],
        );
    StoreApi.reviews = (String uid) => Stream<List<Map<String, dynamic>>>.value(
          <Map<String, dynamic>>[],
        );
  });

  testWidgets('after sign-in the dashboard paints content',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('ar'),
        home: const Home(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull,
        reason: 'building the dashboard threw');

    expect(find.byType(DashboardBody), findsOneWidget,
        reason: 'the dashboard did not build after sign-in');

    final Size size = tester.getSize(find.byType(DashboardBody));
    expect(size.height, greaterThan(400),
        reason: 'the dashboard built but painted nothing');

    expect(find.byType(BottomNavigationBar), findsOneWidget,
        reason: 'the seller bottom bar did not paint');
  });
}
