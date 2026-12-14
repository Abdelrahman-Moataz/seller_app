import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:emart_seller/views/splash_screen/splash_screen.dart';

import 'package:emart_seller/services/push.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'const/const.dart';
import 'services/appearance.dart';
import 'services/language.dart';
import 'theme/ordbek.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Do not call intl's initializeDateFormatting here. flutter_localizations
  // installs intl's date data for the app's locale itself, and initialising it
  // first leaves intl holding a const patterns map that the delegate then
  // writes into - which crashes the whole app with "Cannot modify unmodifiable
  // map" the moment the first screen builds.
  // The shop reads and writes through Supabase.
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  // Firebase is started for one reason: the notification pipe (FCM). No data
  // and no sign-in goes through it any more. A build with no Firebase config
  // must still open.
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // No Firebase config on this build: the shop does not need it.
  }
  // A notification that arrives while the app is not running is handled in its
  // own isolate, so the handler is registered before anything else starts.
  FirebaseMessaging.onBackgroundMessage(pushBackgroundHandler);

  // The language chosen last time, so the shop opens in it.
  final String language = await loadLanguage();
  // The appearance chosen last time. Light unless the shop picked otherwise.
  final ThemeMode appearance = await loadAppearance();

  runApp(RestartWidget(
      child: MyApp(languageCode: language, appearance: appearance)));

  // After the first screen exists: the permission dialog needs something to sit
  // on, and a build without Firebase config must still open.
  Future<void>.delayed(const Duration(milliseconds: 400), Push.start);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.languageCode = 'ar', this.appearance = ThemeMode.light});

  /// The language the shop opens in, from the choice saved on the device.
  final String languageCode;

  /// Light, dark, or the phone's own setting.
  final ThemeMode appearance;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Every screen reads its colours from this, so it is set before the first
    // screen builds, and again when the phone's own setting changes.
    ordbekBrightness = brightnessOf(widget.appearance);
    checkUser();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (widget.appearance != ThemeMode.system) return;
    setState(() => ordbekBrightness = brightnessOf(widget.appearance));
  }

  // The splash reads the session itself when it hands over, so the app no
  // longer has to hold a copy of the sign-in state here.
  checkUser() {}

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: appName,
      // One motion language with the buyer app: pages slide in from the
      // reading edge, which also lets a product photo grow into its screen.
      defaultTransition: Transition.cupertino,
      // The language in use, which changes when one is picked; the saved choice
      // is only the starting point.
      locale: Get.locale ?? Locale(widget.languageCode),
      fallbackLocale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
      theme: Ordbek.theme(Brightness.light),
      darkTheme: Ordbek.theme(Brightness.dark),
      themeMode: widget.appearance,
    );
  }
}
