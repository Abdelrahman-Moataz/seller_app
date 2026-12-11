import 'package:emart_seller/services/image_store.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class ProfileController extends GetxController {
  Map<String, dynamic> snapshotData = <String, dynamic>{};
  var profileImPath = ''.obs;
  var profileImageLink = '';
  var isLoading = false.obs;

  ///textField

  var nameController = TextEditingController();
  var oldPassController = TextEditingController();
  var newPassController = TextEditingController();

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
      VxToast.show(context, msg: e.toString());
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

  changeAuthPassword({email, password, newPassword}) async {
    final cred = EmailAuthProvider.credential(email: email, password: password);

    await currentUser!.reauthenticateWithCredential(cred).then((value) {
      currentUser!.updatePassword(newPassword);
    }).catchError((error) {
      print(error.toString());
    });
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
