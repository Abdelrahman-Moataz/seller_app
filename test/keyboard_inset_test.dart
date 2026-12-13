// The keyboard must never cover the field being typed into.
//
// Every form is pumped with a 300 px bottom inset standing in for the phone
// keyboard, its last field takes focus, and that field has to end up above the
// inset, inside a scroll view that really moves. A screen that sets
// resizeToAvoidBottomInset: false, or keeps its fields in a fixed Column,
// fails here.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/controllers/profile_controller.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/auth_screen/signup_screen.dart';
import 'package:emart_seller/views/messages_screen/chat_screen.dart';
import 'package:emart_seller/views/product_screen/add_new_product.dart';
import 'package:emart_seller/views/profile_screen/edit_prfile_screen.dart';
import 'package:emart_seller/views/shop_screen/shop_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Stands in for the phone keyboard: 300 logical pixels off the bottom.
const double keyboardHeight = 300;
const Size phone = Size(412, 900);

/// Every screen a vendor types into.
final Map<String, Widget Function()> forms = <String, Widget Function()>{
  'sign in': () => const LoginScreen(),
  'sign up': () => const SignupScreen(),
  'edit profile': () => const EditProfileScreen(userName: 'Demo shop'),
  'add product': () => const AddProduct(),
  'shop settings': () => const ShopSettings(),
};

Widget _app(Widget child, Locale locale) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewInsets: const EdgeInsets.only(bottom: keyboardHeight),
          ),
          child: child,
        ),
      ),
    );

/// A message document without a Firebase project behind it.
class _FakeDoc implements Map<String, dynamic> {
  _FakeDoc(this._fields);

  final Map<String, dynamic> _fields;

  @override
  dynamic operator [](Object? key) => _fields[key];

  @override
  void operator []=(String key, dynamic value) => _fields[key] = value;

  @override
  void addAll(Map<String, dynamic> other) => _fields.addAll(other);

  @override
  void addEntries(Iterable<MapEntry<String, dynamic>> newEntries) =>
      _fields.addEntries(newEntries);

  @override
  Map<RK, RV> cast<RK, RV>() => _fields.cast<RK, RV>();

  @override
  void clear() => _fields.clear();

  @override
  bool containsKey(Object? key) => _fields.containsKey(key);

  @override
  bool containsValue(Object? value) => _fields.containsValue(value);

  @override
  Iterable<MapEntry<String, dynamic>> get entries => _fields.entries;

  @override
  void forEach(void Function(String key, dynamic value) action) =>
      _fields.forEach(action);

  @override
  bool get isEmpty => _fields.isEmpty;

  @override
  bool get isNotEmpty => _fields.isNotEmpty;

  @override
  Iterable<String> get keys => _fields.keys;

  @override
  int get length => _fields.length;

  @override
  Map<K2, V2> map<K2, V2>(
          MapEntry<K2, V2> Function(String key, dynamic value) convert) =>
      _fields.map(convert);

  @override
  dynamic putIfAbsent(String key, dynamic Function() ifAbsent) =>
      _fields.putIfAbsent(key, ifAbsent);

  @override
  dynamic remove(Object? key) => _fields.remove(key);

  @override
  void removeWhere(bool Function(String key, dynamic value) test) =>
      _fields.removeWhere(test);

  @override
  dynamic update(String key, dynamic Function(dynamic value) update,
          {dynamic Function()? ifAbsent}) =>
      _fields.update(key, update, ifAbsent: ifAbsent);

  @override
  void updateAll(dynamic Function(String key, dynamic value) update) =>
      _fields.updateAll(update);

  @override
  Iterable<dynamic> get values => _fields.values;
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
  });

  for (final String locale in <String>['ar', 'en']) {
    for (final MapEntry<String, Widget Function()> form in forms.entries) {
      testWidgets(
          '${form.key}: the field being typed into stays above the keyboard '
          '($locale)', (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(phone);
        await tester.pumpWidget(_app(form.value(), Locale(locale)));
        await tester.pump(const Duration(milliseconds: 300));

        final Finder fields = find.byType(TextFormField);
        expect(fields, findsWidgets,
            reason: '${form.key} has no field to type into');

        // The field has to live in something that can scroll, otherwise the
        // keyboard simply covers it.
        final Finder scrollable = find.ancestor(
            of: fields.last, matching: find.byType(Scrollable));
        expect(scrollable, findsWidgets,
            reason: '${form.key} keeps its fields in a fixed column, so the '
                'keyboard covers the field being typed into');

        final ScrollPosition position =
            tester.state<ScrollableState>(scrollable.first).position;
        if (position.maxScrollExtent > 0) {
          final double before = position.pixels;
          await tester.drag(scrollable.first, const Offset(0, -80));
          await tester.pump(const Duration(milliseconds: 300));
          expect(position.pixels, greaterThan(before),
              reason: '${form.key} has a scroll view that does not move');
        }

        await tester.showKeyboard(fields.last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final double keyboardTop = phone.height - keyboardHeight;
        expect(
            tester.getBottomLeft(fields.last).dy, lessThanOrEqualTo(keyboardTop),
            reason: '${form.key} leaves the field being typed into under the '
                'keyboard in $locale');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the chat composer stays above the keyboard',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(phone);
    await tester.pumpWidget(_app(const ChatScreen(), const Locale('ar')));
    await tester.pump(const Duration(milliseconds: 300));

    final Finder composer = find.byType(TextFormField);
    expect(composer, findsOneWidget,
        reason: 'the composer is missing: without a Firebase project the '
            'screen must still show its composer and say what went wrong');
    expect(tester.getBottomLeft(composer).dy,
        lessThanOrEqualTo(phone.height - keyboardHeight),
        reason: 'the composer is behind the keyboard');
  });

  testWidgets('the conversation opens at the newest message, at the bottom',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(phone);
    final List<Map<String, dynamic>> docs = <Map<String, dynamic>>[
      _FakeDoc(<String, dynamic>{
        'uid': 'shopper',
        'msg': 'first message',
        'created_on': null,
      }),
      _FakeDoc(<String, dynamic>{
        'uid': 'shopper',
        'msg': 'latest message',
        'created_on': null,
      }),
    ];
    await tester.pumpWidget(_app(
      ChatMessageList(docs: docs),
      const Locale('ar'),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.widget<ListView>(find.byType(ListView)).reverse, isTrue,
        reason: 'the list must open at the newest message and stay there when '
            'the keyboard opens');
    final double newest = tester.getCenter(find.text('latest message')).dy;
    final double oldest = tester.getCenter(find.text('first message')).dy;
    expect(newest, greaterThan(oldest),
        reason: 'the newest message must sit at the bottom, nearest the '
            'composer');
  });
}
