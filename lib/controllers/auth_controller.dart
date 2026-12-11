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
