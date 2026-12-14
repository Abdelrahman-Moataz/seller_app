import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/push.dart';
import 'package:emart_seller/services/auth_errors.dart';
import 'package:emart_seller/services/store.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;

  /// The last auth failure, already phrased for a person. Null when there is
  /// nothing to show under the fields.
  var authError = Rxn<String>();

  ///text controller

  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  var nameController = TextEditingController();
  var passwordRetypeController = TextEditingController();

  ///login method

  Future<AuthResponse?> loginMethod({context}) async {
    AuthResponse? response;
    authError.value = null;

    try {
      response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } catch (e) {
      // Every failure, not only AuthException: one actionable sentence on the
      // screen, the raw error to the log.
      authError.value = friendlyAuthError(e);
    }
    return response;
  }

  /// Asks the backend to email a password-reset link. Returns null when the
  /// person should be told a link is on its way, or the sentence to show when
  /// the request failed.
  Future<String?> requestPasswordReset(String email) async {
    final String address = email.trim();
    if (address.isEmpty) return AuthMessages.missingEmail();
    try {
      await supabase.auth.resetPasswordForEmail(address);
      return null;
    } catch (e) {
      return passwordResetError(e);
    }
  }

  ///storing data method
  storeUserData({name, password, email}) async {
    // The password is never written to the database; the auth service keeps a
    // hash of it.
    await Store.saveShop(<String, dynamic>{
      'vendor_name': '$name',
      'email': '$email',
      'image_url': '',
    });
  }

  ///signup method

  Future<AuthResponse?> signupMethod({email, password, context}) async {
    AuthResponse? response;
    authError.value = null;

    try {
      response = await supabase.auth.signUp(email: email, password: password);
      if (response.session == null && response.user != null) {
        authError.value = AuthMessages.emailNotConfirmed();
      }
    } catch (e) {
      authError.value = friendlyAuthError(e);
    }
    return response;
  }

  ///signOut method

  signOutMethod(context) async {
    try {
      // This phone must stop receiving the account's notifications before the
      // session goes, because the token row belongs to the account.
      await Push.forgetToken();
      await supabase.auth.signOut();
    } catch (e) {
      VxToast.show(context, msg: friendlyError(e));
    }
  }
}
