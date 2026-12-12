import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/auth_errors.dart';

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

  Future<UserCredential?> loginMethod({context}) async {
    UserCredential? userCredential;
    authError.value = null;

    try {
      userCredential = await auth.signInWithEmailAndPassword(
          email: emailController.text, password: passwordController.text);
    } catch (e) {
      // Every failure, not only FirebaseAuthException: one actionable sentence
      // on the screen, the raw error to the log. An uncaught error here would
      // leave the button spinning with nothing said.
      authError.value = friendlyAuthError(e);
    }
    return userCredential;
  }

  /// Asks Firebase to email a password-reset link. Returns null when the person
  /// should be told a link is on its way, or the sentence to show when the
  /// request failed. An address with no account returns null as well, so the
  /// screen never says which emails exist.
  Future<String?> requestPasswordReset(String email) async {
    final String address = email.trim();
    if (address.isEmpty) return AuthMessages.missingEmail();
    try {
      await auth.sendPasswordResetEmail(email: address);
      return null;
    } catch (e) {
      return passwordResetError(e);
    }
  }

  ///storing data method
  storeUserData({name, password, email}) async {
    DocumentReference store =
        fireStore.collection(vendorsCollection).doc(currentUser!.uid);
    // The password is never written to the database; Firebase Auth keeps it.
    store.set({
      'vendor_name': name,
      'email': email,
      'imageUrl': '',
      'id': currentUser!.uid,
    });
  }

  ///signup method

  Future<UserCredential?> signupMethod({email, password, context}) async {
    UserCredential? userCredential;
    authError.value = null;

    try {
      userCredential = await auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      authError.value = friendlyAuthError(e);
    }
    return userCredential;
  }

  ///signOut method

  signOutMethod(context) async {
    try {
      await auth.signOut();
    } catch (e) {
      VxToast.show(context, msg: friendlyError(e));
    }
  }
}
