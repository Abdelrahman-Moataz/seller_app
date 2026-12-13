import 'package:flutter/gestures.dart';
import 'package:emart_seller/views/legal_screen.dart';
import 'package:emart_seller/l10n/tr.dart';
import '../../const/const.dart';
import '../../controllers/auth_controller.dart';
import '../../services/auth_errors.dart';
import '../../widgets/auth_error_banner.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/our_button.dart';
import '../home_screen/home.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool? isCheck = false;
  var controller = Get.put(AuthController());

  //text controller

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      // The keyboard shrinks the body instead of covering the form, and the
      // form scrolls, so the field being typed into stays above it.
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Center(
            child: Column(
              children: [
            (context.screenHeight * 0.1).heightBox,
            10.heightBox,
            "Join the $appName".text.color(inkColor).size(18).make(),
            15.heightBox,
            Obx(
              () => Column(
                children: [
                  customTextField(
                      label: tr("Name"),
                      hint: nameHint,
                      controller: controller.nameController,
                      isPass: false),
                  customTextField(
                      label: tr("Email"),
                      hint: emailHint,
                      controller: controller.emailController,
                      isPass: false),
                  customTextField(
                      label: tr("Password"),
                      hint: passwordHint,
                      controller: controller.passwordController,
                      isPass: true),
                  customTextField(
                      label: tr("Retype password"),
                      hint: passwordHint,
                      controller: controller.passwordRetypeController,
                      isPass: true),
                  Column(
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            checkColor: red,
                            value: isCheck,
                            onChanged: (newValue) {
                              setState(() {
                                isCheck = newValue;
                              });
                            },
                          ),
                          10.widthBox,
                          Expanded(
                            child: RichText(
                              text: TextSpan(children: [
                                TextSpan(
                                  text: tr("I agree to the "),
                                  style: TextStyle(color: white),
                                ),
                                TextSpan(
                                  text: termsAndCon,
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => Get.to(() =>
                                        const LegalScreen(kind: 'terms')),
                                  style: TextStyle(color: white),
                                ),
                                TextSpan(
                                  text: " & ",
                                  style: TextStyle(color: white),
                                ),
                                TextSpan(
                                  text: privacyPolicy,
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => Get.to(() =>
                                        const LegalScreen(kind: 'privacy')),
                                  style: TextStyle(color: white),
                                ),
                              ]),
                            ),
                          ),
                        ],
                      ),

                      5.heightBox,
                      AuthErrorBanner(message: controller.authError.value),
                      //ourButton().box.width(context.screenWidth - 50).make(),

                      controller.isLoading.value
                          ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(red),
                            )
                          : ourButton(
                                  onPress: () async {
                                    if (isCheck != false) {
                                      controller.isLoading(true);
                                      try {
                                        await controller
                                            .signupMethod(
                                                context: context,
                                                email: controller
                                                    .emailController.text,
                                                password: controller
                                                    .passwordController.text)
                                            .then((value) {
                                          return controller.storeUserData(
                                              email: controller
                                                  .emailController.text,
                                              password: controller
                                                  .passwordController.text,
                                              name: controller
                                                  .nameController.text);
                                        }).then((value) {
                                          VxToast.show(context,
                                              msg: "logged In");
                                          Get.offAll(() => const Home());
                                        });
                                      } catch (e) {
                                        await supabase.auth.signOut();
                                        controller.authError.value =
                                            friendlyAuthError(e);
                                        controller.isLoading(false);
                                      }
                                    }
                                  },
                                  color: isCheck == true ? red : lightGrey,
                                  title: tr("Sign up"))
                              .box
                              .width(context.screenWidth - 50)
                              .make(),

                      10.heightBox,

                      //wrapping into gesture detector of velocity x

                      RichText(
                        text: TextSpan(children: [
                          TextSpan(
                              text: tr("Already Have An Account   "),
                              style: TextStyle(
                                color: white,
                              )),
                          TextSpan(
                              text: login,
                              style: TextStyle(
                                color: red,
                              )),
                        ]),
                      ).onTap(() {
                        Get.to(() => const LoginScreen());
                      }),
                    ],
                  ),
                ],
              )
                  .box
                  .color(Colors.deepPurpleAccent)
                  .rounded
                  .padding(const EdgeInsets.all(16))
                  .width(context.screenWidth - 70)
                  .shadowSm
                  .make(),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
