import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:emart_seller/services/delivery.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/views/order_screen/componens/delivery_summary.dart';
import 'package:emart_seller/views/shop_screen/delivery_prices_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Future<void> _fonts() async {
  final File icons = File(
      '${Platform.environment['FLUTTER_ROOT'] ?? '/home/sandbox/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final FontLoader l = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(
          ByteData.view(icons.readAsBytesSync().buffer)));
    await l.load();
  }
  for (final String w in <String>['Regular', 'Bold', 'Medium']) {
    final File f = File('assets/fonts/Tajawal-$w.ttf');
    if (!f.existsSync()) continue;
    final FontLoader l = FontLoader('Tajawal')
      ..addFont(Future<ByteData>.value(
          ByteData.view(f.readAsBytesSync().buffer)));
    await l.load();
  }
}

Widget _app(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Ordbek.theme(Brightness.light),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

Future<void> _shoot(WidgetTester tester, GlobalKey key, String path) async {
  if (!Directory('/downloads').existsSync()) return;
  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(png!.buffer.asUint8List(), flush: true);
  });
}

void main() {
  testWidgets('the shop sees what delivery was charged', (tester) async {
    Get.testMode = true;
    Get.updateLocale(const Locale('ar'));
    await tester.runAsync(_fonts);
    await tester.binding.setSurfaceSize(const Size(412, 330));
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(_app(Scaffold(
      backgroundColor: const Color(0xFFF4F6F7),
      body: RepaintBoundary(
        key: key,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DeliverySummaryCard(order: <String, dynamic>{
            'delivery_governorate': 'alexandria',
            'subtotal': 4340,
            'delivery_fee': 55,
            'total_amount': '4395',
          }),
        ),
      ),
    )));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('الإسكندرية'), findsOneWidget);
    expect(find.text('4,395 ج.م'), findsOneWidget);
    await _shoot(tester, key, '/downloads/seller-delivery.png');
  });

  testWidgets('the shop sets a price for every governorate', (tester) async {
    Get.testMode = true;
    Get.updateLocale(const Locale('ar'));
    await tester.runAsync(_fonts);
    await tester.binding.setSurfaceSize(const Size(412, 760));
    final GlobalKey key = GlobalKey();
    final List<DeliveryZone> zones = <DeliveryZone>[
      for (final MapEntry<String, List<String>> e in governorates.entries)
        DeliveryZone(
            code: e.key,
            nameAr: e.value[0],
            nameEn: e.value[1],
            fee: e.key == 'cairo' || e.key == 'giza' || e.key == 'qalyubia'
                ? 40
                : 55,
            etaDays: 2,
            active: true),
    ];
    await tester.pumpWidget(_app(RepaintBoundary(
        key: key, child: DeliveryPrices(initial: zones))));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('القاهرة'), findsOneWidget);
    await _shoot(tester, key, '/downloads/seller-delivery-prices.png');
  });
}
