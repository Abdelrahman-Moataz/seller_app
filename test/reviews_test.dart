// The vendor's average rating comes from the reviews shoppers wrote, not from
// the empty p_rating field the product form has always saved.

import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a rating reads as a whole number from either shape', () {
    expect(ratingValue(5), 5);
    expect(ratingValue('4'), 4);
    expect(ratingValue(3.0), 3);
    expect(ratingValue(''), 0);
    expect(ratingValue(null), 0);
  });

  test('no reviews means no average, not zero', () {
    expect(averageOfReviews(const <Map<String, dynamic>>[]), isNull);
  });

  test('the average is the mean of the reviews', () {
    expect(
      averageOfReviews(<Map<String, dynamic>>[
        <String, dynamic>{'rating': 5},
        <String, dynamic>{'rating': 4},
      ]),
      4.5,
    );
  });

  test('a rating outside one to five is ignored', () {
    expect(
      averageOfReviews(<Map<String, dynamic>>[
        <String, dynamic>{'rating': 5},
        <String, dynamic>{'rating': 0},
        <String, dynamic>{'rating': 9},
      ]),
      5.0,
    );
  });

  testWidgets('the dashboard shows the reviews average', (WidgetTester tester) async {
    await tester.pumpWidget(GetMaterialApp(
      locale: const Locale('ar'),
      home: Scaffold(
        body: DashboardBody(
          products: const <Map<String, dynamic>>[],
          orders: const <Map<String, dynamic>>[],
          reviews: const <Map<String, dynamic>>[
            <String, dynamic>{'rating': 5},
            <String, dynamic>{'rating': 4},
          ],
        ),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('4.5'), findsWidgets);
  });
}
