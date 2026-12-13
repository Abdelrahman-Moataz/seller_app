// Every screen, checked for text you can actually read.
//
// The seller build shipped a palette flip that left white labels on white
// cards: the login screen was the worst of them. Reading contrast by eye is how
// that got through, so it is a test now. Each screen is pumped, every piece of
// text and every icon glyph is found, and its colour is compared with the first
// opaque surface behind it. Anything under the threshold fails with the words
// and the two colours named.

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/controllers/profile_controller.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/auth_screen/signup_screen.dart';
import 'package:emart_seller/views/home_screen/home_screen.dart';
import 'package:emart_seller/views/messages_screen/messages_screen.dart';
import 'package:emart_seller/views/order_screen/order_details.dart';
import 'package:emart_seller/views/order_screen/order_screen.dart';
import 'package:emart_seller/views/product_screen/add_new_product.dart';
import 'package:emart_seller/views/product_screen/products_screen.dart';
import 'package:emart_seller/views/profile_screen/profile_screen.dart';
import 'package:emart_seller/views/shop_screen/shop_settings_screen.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app(Widget child) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      // The app's own theme: checking colours against a default Material
      // theme would test a screen nobody runs.
      theme: Ordbek.theme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Text with no colour of its own inherits this, as it inherits the
      // theme's body colour in the app. Without it a test renders unstyled
      // text in the framework's own red.
      builder: (BuildContext context, Widget? nav) => DefaultTextStyle(
        style: Ordbek.body,
        child: nav ?? const SizedBox(),
      ),
      home: child,
    );

/// WCAG relative luminance of a colour blended over [over] when translucent.
Color _blend(Color color, Color over) {
  final double a = color.alpha / 255.0;
  if (a >= 1) return color;
  return Color.fromARGB(
    255,
    (color.red * a + over.red * (1 - a)).round(),
    (color.green * a + over.green * (1 - a)).round(),
    (color.blue * a + over.blue * (1 - a)).round(),
  );
}

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The first opaque colour behind an element: a card, a container, a scaffold.
Color? _backgroundOf(Element element) {
  Color? found;
  element.visitAncestorElements((Element ancestor) {
    final Widget w = ancestor.widget;
    Color? color;
    if (w is Container) {
      color = w.color;
      final Decoration? d = w.decoration;
      if (color == null && d is BoxDecoration) {
        // A card painted with a gradient is still an opaque surface: its first
        // colour is what the text sits on.
        color = d.color ??
            (d.gradient is LinearGradient
                ? (d.gradient as LinearGradient).colors.first
                : null);
      }
    } else if (w is ColoredBox) {
      color = w.color;
    } else if (w is DecoratedBox) {
      final Decoration d = w.decoration;
      if (d is BoxDecoration) {
        color = d.color ??
            (d.gradient is LinearGradient
                ? (d.gradient as LinearGradient).colors.first
                : null);
      }
    } else if (w is Material) {
      color = w.color;
    } else if (w is Card) {
      color = w.color;
    } else if (w is Scaffold) {
      color = w.backgroundColor;
    } else if (w is TextField) {
      // A filled field paints its own surface, so that is what its text sits
      // on, not whatever is behind the field.
      color = w.decoration?.fillColor;
    }
    if (color != null && color.alpha == 255) {
      found = color;
      return false;
    }
    return true;
  });
  return found;
}

/// Text and icon glyphs that cannot be read against what is behind them.
List<String> _unreadable(WidgetTester tester) {
  final List<String> bad = <String>[];
  final Finder scaffold = find.byType(Scaffold);
  final Color fallbackBackground = scaffold.evaluate().isEmpty
      ? surfaceColor
      : Theme.of(scaffold.evaluate().first).scaffoldBackgroundColor;

  for (final Element element in find.byType(RichText).evaluate()) {
    final RenderObject? render = element.renderObject;
    if (render is! RenderParagraph) continue;
    final InlineSpan span = render.text;
    final TextStyle style = span.style ?? const TextStyle();
    final Color? declared = style.color;
    if (declared == null) continue;

    final Color background = _backgroundOf(element) ?? fallbackBackground;
    final Color foreground = _blend(declared, background);
    final double ratio = _contrast(foreground, background);
    final bool large = (style.fontSize ?? 14) >= 18 ||
        (style.fontWeight?.index ?? 0) >= FontWeight.w700.index && (style.fontSize ?? 14) >= 14;
    final double required = large ? 3.0 : 4.5;
    if (ratio + 0.01 < required) {
      String hex(Color c) => '#'
          '${c.alpha.toRadixString(16).padLeft(2, '0')}'
          '${c.red.toRadixString(16).padLeft(2, '0')}'
          '${c.green.toRadixString(16).padLeft(2, '0')}'
          '${c.blue.toRadixString(16).padLeft(2, '0')}';
      bad.add('"${span.toPlainText()}" (${hex(declared)} on ${hex(background)} '
          '= ${ratio.toStringAsFixed(2)}:1, needs $required)');
    }
  }
  return bad;
}

Future<void> _check(WidgetTester tester, String name, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(412, 915));
  await tester.pumpWidget(_app(screen));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pump(const Duration(milliseconds: 200));
  expect(_unreadable(tester), isEmpty, reason: '$name has unreadable text');
}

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

    // The tabs read through the store seam; with no Firebase app in a test
    // they answer with nothing rather than throwing at build.
    StoreApi.uid = () => 'vendor-1';
    StoreApi.products =
        (String uid) => Stream<List<Map<String, dynamic>>>.value(const []);
    StoreApi.orders =
        (String uid) => Stream<List<Map<String, dynamic>>>.value(const []);
    StoreApi.messages =
        (String uid) => Stream<List<Map<String, dynamic>>>.value(const []);
    StoreApi.reviews =
        (String uid) => Stream<List<Map<String, dynamic>>>.value(const []);
    // No signed-in vendor in a test: the settings tab says so rather than
    // reaching for a user that is not there.
    StoreApi.profile = (String uid) async => null;
  });

  tearDown(Get.reset);

  final List<Map<String, dynamic>> sampleOrders = <Map<String, dynamic>>[
    <String, dynamic>{
      '_id': 'o1',
      'order_code': 'SD-261200',
      'total_amount': 2450,
      'order_date': DateTime(2026, 12, 13),
      'order_placed': true,
      'order_confirmed': true,
      'payment_status': 'paid',
      'shipping_method': 'Express',
      'order_by_name': 'Nour Hassan',
      'order_by_address': '12 Nile Street',
      'orders': <dynamic>[
        <String, dynamic>{'title': 'Earbuds', 'qty': 2, 'tPrice': 1299},
      ],
    },
  ];

  testWidgets('the sign-in screen can be read', (WidgetTester tester) async {
    await _check(tester, 'sign in', const LoginScreen());
  });

  testWidgets('the sign-up screen can be read', (WidgetTester tester) async {
    await _check(tester, 'sign up', const SignupScreen());
  });

  testWidgets('the dashboard can be read', (WidgetTester tester) async {
    await _check(
      tester,
      'dashboard',
      DashboardBody(
        products: <Map<String, dynamic>>[
          <String, dynamic>{
            'p_name': 'Earbuds',
            'p_price': 1299,
            'p_wishlist': <String>['u1'],
          },
        ],
        orders: sampleOrders,
        shopName: 'Demo shop',
        now: DateTime(2026, 12, 13),
      ),
    );
  });

  testWidgets('the order detail can be read', (WidgetTester tester) async {
    await _check(tester, 'order detail', OrderDetails(data: sampleOrders.first));
  });

  testWidgets('the add-product form can be read', (WidgetTester tester) async {
    await _check(tester, 'add product', const AddProduct());
  });

  testWidgets('shop settings can be read', (WidgetTester tester) async {
    await _check(tester, 'shop settings', const ShopSettings());
  });

  testWidgets('the orders tab can be read', (WidgetTester tester) async {
    await _check(tester, 'orders', const OrderScreen());
  });

  testWidgets('the products tab can be read', (WidgetTester tester) async {
    await _check(tester, 'products', const ProductScreen());
  });

  testWidgets('the messages screen can be read', (WidgetTester tester) async {
    await _check(tester, 'messages', const MessagesScreen());
  });

  testWidgets('the settings tab can be read', (WidgetTester tester) async {
    await _check(tester, 'settings', const ProfileScreen());
  });
}
