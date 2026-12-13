import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:emart_seller/views/splash_screen/splash_screen.dart';

import 'const/const.dart';
import 'theme/ordbek.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Do not call intl's initializeDateFormatting here. flutter_localizations
  // installs intl's date data for the app's locale itself, and initialising it
  // first leaves intl holding a const patterns map that the delegate then
  // writes into - which crashes the whole app with "Cannot modify unmodifiable
  // map" the moment the first screen builds.
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    checkUser();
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
      locale: const Locale('ar'),
      fallbackLocale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
      theme: Ordbek.theme(),
    );
  }
}
