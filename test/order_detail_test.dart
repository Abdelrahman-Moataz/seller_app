// The seller's order detail: it opens, it reads whatever the order holds, and
// moving it forward writes the change back.
//
// The old screen wrote nothing: it passed `data.id` from a plain map, which
// threw before the write, so a vendor could tap Confirm all day and the order
// never moved.

import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/views/order_screen/order_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

final List<String> _writes = <String>[];

Widget _app(dynamic data) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Ordbek.theme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: OrderDetails(data: data),
    );

Future<void> _pump(WidgetTester tester, dynamic data) async {
  Get.updateLocale(const Locale('ar'));
  tester.binding.window.physicalSizeTestValue = const Size(1200, 4800);
  tester.binding.window.devicePixelRatioTestValue = 3.0;
  addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
  addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);
  await tester.pumpWidget(_app(data));
  await tester.pumpAndSettle();
}

Map<String, dynamic> _order({
  String id = 'o1',
  bool placed = true,
  bool confirmed = false,
  bool delivered = false,
  Object? date = '2026-12-13T10:00:00Z',
  List<dynamic>? items,
}) =>
    <String, dynamic>{
      '_id': id,
      'order_code': 'SD-261200',
      'total_amount': 3897,
      'order_date': date,
      'order_placed': placed,
      'order_confirmed': confirmed,
      'order_delivered': delivered,
      'order_by_name': 'Nour Hassan',
      'orders': items ??
          <dynamic>[
            <String, dynamic>{
              'title': 'Wireless earbuds',
              'qty': 3,
              'tPrice': 1299,
              'vendor_id': 'vendor-1',
            },
            <String, dynamic>{
              'title': 'Another shop\'s lamp',
              'qty': 1,
              'tPrice': 500,
              'vendor_id': 'vendor-2',
            },
          ],
    };

bool _switchOn(WidgetTester tester, String label) {
  final SwitchListTile tile = tester.widget<SwitchListTile>(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(SwitchListTile),
    ),
  );
  return tile.value;
}

void main() {
  setUp(() {
    _writes.clear();
    StoreApi.uid = () => 'vendor-1';
    StoreApi.setOrderField = (String docId, String field, dynamic value) async {
      _writes.add('$docId.$field=$value');
    };
  });

  tearDown(Get.reset);

  testWidgets('it opens and shows this shop\'s items only',
      (WidgetTester tester) async {
    await _pump(tester, _order());

    expect(tester.takeException(), isNull);
    expect(find.text('SD-261200'), findsOneWidget);
    expect(find.text('Wireless earbuds'), findsOneWidget);
    // The other shop's line item is not this vendor's business.
    expect(find.text('Another shop\'s lamp'), findsNothing);
  });

  testWidgets('confirming writes the change back, by document id',
      (WidgetTester tester) async {
    await _pump(tester, _order());
    expect(_switchOn(tester, 'تم التأكيد'), isFalse);

    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pumpAndSettle();

    expect(_writes, contains('o1.order_confirmed=true'));
    expect(_switchOn(tester, 'تم التأكيد'), isTrue);
  });

  testWidgets('marking it delivered writes that too',
      (WidgetTester tester) async {
    await _pump(tester, _order(confirmed: true));

    await tester.tap(find.text('تم التوصيل').last);
    await tester.pumpAndSettle();

    expect(_writes, contains('o1.order_delivered=true'));
    expect(_switchOn(tester, 'تم التوصيل'), isTrue);
  });

  testWidgets('a refused write puts the switch back',
      (WidgetTester tester) async {
    StoreApi.setOrderField = (String docId, String field, dynamic value) async {
      throw StateError('permission-denied');
    };
    await _pump(tester, _order(confirmed: true));

    await tester.tap(find.text('تم التوصيل').last);
    await tester.pumpAndSettle();

    // The toast that says the change was refused has its own timer.
    await tester.pump(const Duration(seconds: 4));
    expect(_switchOn(tester, 'تم التوصيل'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an order with no date, no items and no code still draws',
      (WidgetTester tester) async {
    await _pump(tester, <String, dynamic>{'_id': 'o9', 'order_placed': true});

    expect(tester.takeException(), isNull);
    expect(find.text('بدون تاريخ'), findsOneWidget);
    expect(find.text('لا توجد منتجات في هذا الطلب'), findsOneWidget);
    expect(find.text('بدون رقم'), findsOneWidget);
  });

  testWidgets('a missing date says so', (WidgetTester tester) async {
    await _pump(tester, _order(date: null));
    expect(find.text('بدون تاريخ'), findsOneWidget);
  });

  testWidgets('a date stored as text formats', (WidgetTester tester) async {
    await _pump(tester, _order(date: '2026-12-11T18:20:00Z'));
    expect(find.text('بدون تاريخ'), findsNothing);
    expect(find.textContaining('ديسمبر'), findsWidgets);
  });

  testWidgets('an unreadable order says so instead of crashing',
      (WidgetTester tester) async {
    await _pump(tester, null);
    expect(tester.takeException(), isNull);
    expect(find.text('تعذر قراءة هذا الطلب'), findsOneWidget);
  });
}
