import 'dart:async';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/home_screen/home.dart';

/// First screen on a cold start: the mark, the name, the build's version and
/// the credit line, then the shop.
///
/// The version is the one the build was made from, passed in by the build
/// itself (--dart-define=APP_VERSION=...), so it can never drift from the APK
/// it is printed on.
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _handover;

  @override
  void initState() {
    super.initState();
    _handover = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Get.offAll(() => _signedIn() ? const Home() : const LoginScreen());
    });
  }

  /// Firebase can be absent (tests, a broken install); treat that as signed
  /// out rather than crashing on the way in.
  bool _signedIn() {
    try {
      return currentUser != null;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _handover?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandColor,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: Ordbek.liftShadow,
                    ),
                    child: Image.asset(icLogo, width: 84, height: 84),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    appName,
                    textDirection: TextDirection.ltr,
                    style: Ordbek.title.copyWith(
                      color: whiteColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr('The shop side of Ordbek'),
                    textAlign: TextAlign.center,
                    style: Ordbek.body.copyWith(
                      color: whiteColor.withOpacity(0.82),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 46,
                      height: 4,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'الإصدار $appVersion',
                      textDirection: TextDirection.ltr,
                      style: Ordbek.caption.copyWith(
                        color: whiteColor.withOpacity(0.72),
                      ),
                    ),
                    // The preview build says so on the first screen, so the two
                    // builds on his phone are never mistaken for each other.
                    if (isPreviewBuild) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Supabase preview',
                        textDirection: TextDirection.ltr,
                        style: Ordbek.caption.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      credit,
                      textDirection: TextDirection.ltr,
                      style: Ordbek.caption.copyWith(
                        color: whiteColor.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
