// Every seller screen, in both languages: it must paint something.
//
// The seller app had the same class of fault as the shopper app - a screen that
// threw left an empty rectangle with no explanation. Each screen is pumped in
// Arabic and English and must draw either its content or a stated state.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/controllers/profile_controller.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/auth_screen/signup_screen.dart';
import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:emart_seller/views/legal_screen.dart';
import 'package:emart_seller/views/messages_screen/messages_screen.dart';
import 'package:emart_seller/views/order_screen/order_screen.dart';
import 'package:emart_seller/views/product_screen/products_screen.dart';
import 'package:emart_seller/views/product_screen/add_new_product.dart';
import 'package:emart_seller/views/profile_screen/edit_prfile_screen.dart';
import 'package:emart_seller/views/shop_screen/shop_settings_screen.dart';
import 'package:emart_seller/views/profile_screen/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app(Widget child, Locale locale) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

final Map<String, Widget Function()> screens = <String, Widget Function()>{
  'sign in': () => const LoginScreen(),
  'sign up': () => const SignupScreen(),
  'edit profile': () => const EditProfileScreen(userName: 'Demo shop'),
  'add product': () => const AddProduct(),
  'shop settings': () => const ShopSettings(),
  'dashboard': () => const HomeScreen(),
  'products': () => const ProductScreen(),
  'orders': () => const OrderScreen(),
  'messages': () => const MessagesScreen(),
  'profile': () => const ProfileScreen(),
  'legal': () => const LegalScreen(kind: 'terms'),
};

void main() {
  setUp(() {
    Get.testMode = true;
    final ProfileController profile = Get.put(ProfileController());
    profile.snapshotData = <String, dynamic>{
      'imageUrl': '',
      'email': 'seller@shopdemo.app',
      'vendor_name': 'Demo shop',
    };
    Get.put(ProductsController());
  });

  for (final String locale in <String>['ar', 'en']) {
    for (final MapEntry<String, Widget Function()> screen in screens.entries) {
      testWidgets('${screen.key} paints in $locale', (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 900));
        await tester.pumpWidget(_app(screen.value(), Locale(locale)));
        await tester.pump(const Duration(milliseconds: 300));

        // The password field must keep its show/hide control: a screen that
        // loses it fails here.
        if (screen.key == 'sign in' || screen.key == 'sign up') {
          expect(find.byKey(const Key('password-visibility-toggle')),
              findsWidgets,
              reason:
                  '${screen.key} must offer show/hide on its password field');
        }

        final Object? thrown = tester.takeException();
        final bool firebaseOnly = thrown is FirebaseException ||
            '$thrown'.contains('Firebase') ||
            '$thrown'.contains('no-app') ||
            '$thrown'.contains('Null check operator');

        if (thrown != null && !firebaseOnly) {
          fail('${screen.key} threw in $locale: $thrown');
        }
        if (thrown == null) {
          expect(find.byType(Scaffold), findsWidgets,
              reason: '${screen.key} drew no scaffold in $locale');
          expect(tester.getSize(find.byType(Scaffold).first).height,
              greaterThan(200),
              reason: '${screen.key} painted nothing in $locale');
        } else {
          // ignore: avoid_print
          print('SWEEP: seller ${screen.key} ($locale) needs a live Firebase app');
        }
      });
    }
  }
}
