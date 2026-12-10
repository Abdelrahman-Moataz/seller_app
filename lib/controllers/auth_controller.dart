import 'package:emart_seller/const/const.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;

  ///text controller

  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  var nameController = TextEditingController();
  var passwordRetypeController = TextEditingController();

  ///login method

  Future<UserCredential?> loginMethod({context}) async {
    UserCredential? userCredential;

    try {
      userCredential = await auth.signInWithEmailAndPassword(
          email: emailController.text, password: passwordController.text);
    } on FirebaseAuthException catch (e) {
      VxToast.show(context, msg: e.toString());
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

    try {
      userCredential = await auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on FirebaseAuthException catch (e) {
      VxToast.show(context, msg: e.toString());
    }
    return userCredential;
  }

  ///signOut method

  signOutMethod(context) async {
    try {
      await auth.signOut();
    } catch (e) {
      VxToast.show(context, msg: e.toString());
    }
  }
}
