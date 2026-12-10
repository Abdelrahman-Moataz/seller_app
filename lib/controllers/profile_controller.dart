import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class ProfileController extends GetxController {
  late QueryDocumentSnapshot snapshotData;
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

  ///upload profile image
  uploadProfileImage() async {
    var fileName = basename(profileImPath.value);
    var destination = 'images/${currentUser!.uid}/$fileName';
    Reference ref = FirebaseStorage.instance.ref().child(destination);
    await ref.putFile(File(profileImPath.value));
    profileImageLink = await ref.getDownloadURL();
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
