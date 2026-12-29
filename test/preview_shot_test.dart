import 'dart:io';
import 'dart:typed_data';

import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../tool/preview_data.dart';

Future<void> _loadFont(String family, String path) async {
  final File file = File(path);
  if (!file.existsSync()) return;
  final ByteData data = ByteData.view(file.readAsBytesSync().buffer);
  final FontLoader loader = FontLoader(family)..addFont(Future.value(data));
  await loader.load();
}

Widget _app() {
  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    theme: ThemeData(
      fontFamily: 'Tajawal',
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
    ),
    home: Scaffold(
      body: DashboardBody(
        products: previewProducts,
        orders: previewOrders,
        shopName: 'Shop Demo Store',
        interactive: false,
        now: DateTime(2026, 12, 10, 12),
      ),
    ),
  );
}

void main() {
  tearDown(() {
    debugDisableShadows = true;
  });

  testWidgets('seller dashboard', (WidgetTester tester) async {
    debugDisableShadows = false;
    await tester.runAsync(() async {
      await _loadFont('Tajawal', 'assets/fonts/Tajawal-Regular.ttf');
      await _loadFont('Tajawal', 'assets/fonts/Tajawal-Medium.ttf');
      await _loadFont('Tajawal', 'assets/fonts/Tajawal-Bold.ttf');
      await _loadFont(
          'MaterialIcons',
          '${Platform.environment['FLUTTER_ROOT'] ?? '/tmp/fl/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    });
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(_app());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 1200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/seller_dashboard.png'),
    );
    debugDisableShadows = true;
  });
}
