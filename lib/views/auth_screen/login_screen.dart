import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/auth_controller.dart';
import 'package:emart_seller/views/auth_screen/signup_screen.dart';
import 'package:emart_seller/views/home_screen/home.dart';
import 'package:emart_seller/widgets/auth_error_banner.dart';
import 'package:emart_seller/widgets/password_reset_dialog.dart';
import 'package:emart_seller/widgets/custom_textfield.dart';
import 'package:emart_seller/widgets/our_button.dart';
import 'package:emart_seller/widgets/text_style.dart';

import '../../widgets/loading_indecator.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  /// The password starts hidden; the eye control switches it.
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    var controller = Get.put(AuthController());
    return Scaffold(
      backgroundColor: purpleColor,
      // The keyboard shrinks the body instead of covering the form, and the
      // form scrolls, so the field being typed into stays above it.
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        30.heightBox,
                        normalText(text: welcome, size: 18.0, color: whiteColor),
                        Row(
                          children: [
                            Image.asset(
                              icLogo,
                              width: 70,
                              height: 70,
                            )
                                .box
                                .border(color: white)
                                .rounded
                                .padding(const EdgeInsets.all(8))
                                .make(),
                            10.widthBox,
                            // The shop name can be long, and a Row does not
                            // wrap: without this it overflowed the header on a
                            // narrow phone.
                            Expanded(
                              child: boldText(text: appName, size: 20.0, color: whiteColor),
                            ),
                          ],
                        ),
                        40.heightBox,
                        normalText(
                            text: logInTo, size: 18.0, color: whiteColor),
                        10.heightBox,
                        Obx(
                          () => Column(
                            children: [
                              TextFormField(
                                controller: controller.emailController,
                                scrollPadding:
                                    keyboardScrollPadding(context),
                                decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: textfieldGrey,
                                  prefixIcon: Icon(
                                    Icons.email,
                                    color: purpleColor,
                                  ),
                                  hintText: emailHint,
                                  border: InputBorder.none,
                                ),
                              ),
                              10.heightBox,
                              TextFormField(
                                obscureText: _hidden,
                                controller: controller.passwordController,
                                scrollPadding:
                                    keyboardScrollPadding(context),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: textfieldGrey,
                                  prefixIcon: const Icon(
                                    Icons.lock,
                                    color: purpleColor,
                                  ),
                                  suffixIcon: IconButton(
                                    key: const Key('password-visibility-toggle'),
                                    tooltip: _hidden
                                        ? tr('Show password')
                                        : tr('Hide password'),
                                    constraints: const BoxConstraints(
                                        minWidth: 48, minHeight: 48),
                                    icon: Icon(
                                      _hidden
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: purpleColor,
                                    ),
                                    onPressed: () =>
                                        setState(() => _hidden = !_hidden),
                                  ),
                                  hintText: passwordHint,
                                  border: InputBorder.none,
                                ),
                              ),
                              // The failure, in words a vendor can act on.
                              AuthErrorBanner(
                                  message: controller.authError.value),
                              10.heightBox,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  // Two buttons side by side overflowed a
                                  // narrow phone; each takes half the width and
                                  // wraps its label.
                                  Expanded(
                                    child: TextButton(
                                      onPressed: () => showPasswordResetDialog(
                                        context,
                                        sender:
                                            controller.requestPasswordReset,
                                        initialEmail:
                                            controller.emailController.text,
                                      ),
                                      child: normalText(
                                        text: forgotPassword,
                                        color: purpleColor,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: TextButton(
                                      onPressed: () {
                                        Get.to(() => const SignupScreen());
                                      },
                                      child: normalText(
                                        text: tr("Click here to SignUp"),
                                        color: purpleColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              20.heightBox,
                              SizedBox(
                                width: context.screenWidth - 100,
                                child: controller.isLoading.value
                                    ? loadingIndicator()
                                    : ourButton(
                                        title: login,
                                        onPress: () async {
                                          //Get.to(() => const Home());
                                          controller.isLoading(true);
                                          await controller
                                              .loginMethod(context: context)
                                              .then((value) {
                                            if (value != null) {
                                              VxToast.show(context,
                                                  msg: "logged in");
                                              controller.isLoading(false);
                                              Get.offAll(
                                                  () => const Home());
                                            } else {
                                              controller.isLoading(false);
                                            }
                                          });
                                        },
                                      ),
                              ),
                            ],
                          )
                              .box
                              .white
                              .rounded
                              .outerShadowMd
                              .padding(const EdgeInsets.all(8))
                              .make(),
                        ),
                        10.heightBox,
                        Center(
                          child: normalText(
                            text: anyProblem,
                            color: whiteColor,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Center(
                        // Latin text on an Arabic page: without its own
                        // direction the "@" jumps to the end of the line.
                        child: Text(
                          credit,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: whiteColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
