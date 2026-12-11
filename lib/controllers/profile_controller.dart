import 'package:emart_seller/services/image_store.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/auth_errors.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:emart_seller/services/data_errors.dart';

class ProfileController extends GetxController {
  Map<String, dynamic> snapshotData = <String, dynamic>{};
  var profileImPath = ''.obs;
  var profileImageLink = '';
  var isLoading = false.obs;

  ///textField

  var nameController = TextEditingController();
  var oldPassController = TextEditingController();
  var newPassController = TextEditingController();

  /// The last password-change failure, already phrased for a person.
  var passwordError = Rxn<String>();

  /// shop controllers

  var shopNameController = TextEditingController();
  var shopAddressController = TextEditingController();
  var shopMobileController = TextEditingController();
  var shopWebSiteController = TextEditingController();
  var shopDescController = TextEditingController();

  changeImage(context) async {
    try {
      final img = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (img == null) return;
      profileImPath.value = img.path;
    } on PlatformException catch (e) {
      VxToast.show(context, msg: friendlyDataError(e));
    }
  }

  /// The shop photo is stored as a base64 data URI in the vendor document,
  /// the same way product photos are. Cloud Storage is not used at all: a new
  /// Firebase project cannot use it on the free plan.
  uploadProfileImage() async {
    final bytes = await File(profileImPath.value).readAsBytes();
    final encoded = await encodeProductImage(bytes);
    if (encoded != null) profileImageLink = encoded;
  }

  updateProfile({name, password, imgUrl}) async {
    var store = fireStore.collection(vendorsCollection).doc(currentUser!.uid);
    // No password field: changing a password goes through Firebase Auth.
    await store.set({
      'vendor_name': name,
      'imageUrl': imgUrl,
    }, SetOptions(merge: true));
    isLoading(false);
  }

  updateProfileName({name}) async {
    var store = fireStore.collection(vendorsCollection).doc(currentUser!.uid);
    // 'vendor_name' is the key the rest of the app reads.
    await store.set({
      'vendor_name': name,
    }, SetOptions(merge: true));
    isLoading(false);
  }

  updateProfileImage({imgUrl}) async {
    var store = fireStore.collection(vendorsCollection).doc(currentUser!.uid);
    await store.set({
      'imageUrl': imgUrl,
    }, SetOptions(merge: true));
    isLoading(false);
  }

  /// Changes the password through Firebase Auth: re-authenticate with the
  /// current one, then set the new one. Both steps are awaited and the failure
  /// is returned in words, so the screen can show it instead of it vanishing
  /// into a print().
  Future<String?> changeAuthPassword({email, password, newPassword}) async {
    if ('$newPassword'.trim().length < 6) {
      return AuthMessages.weakPassword();
    }
    final cred = EmailAuthProvider.credential(email: email, password: password);
    try {
      await currentUser!.reauthenticateWithCredential(cred);
      await currentUser!.updatePassword(newPassword);
      return null;
    } catch (e) {
      return friendlyAuthError(e);
    }
  }

  updateShop({shopName, shopAddress, shopMobile, shopWebSite, shopDesc}) async {
    var store = fireStore.collection(vendorsCollection).doc(currentUser!.uid);
    await store.set({
      'shop_name': shopName,
      'shop_address': shopAddress,
      'shop_mobile': shopMobile,
      'shop_website': shopWebSite,
      'shop_desc': shopDesc,
    }, SetOptions(merge: true));
    isLoading(false);
  }
}
