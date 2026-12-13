import 'package:emart_seller/services/image_store.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/auth_errors.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/store.dart';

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

  /// The shop photo goes to the profile-images bucket and the row keeps its
  /// URL. The reader still accepts a data URI, so an older row keeps its photo.
  uploadProfileImage() async {
    final bytes = await File(profileImPath.value).readAsBytes();
    final encoded = await encodeProductImage(bytes);
    if (encoded != null) profileImageLink = encoded;
  }

  updateProfile({name, password, imgUrl}) async {
    // No password field: changing a password goes through the auth service.
    await Store.saveShop(<String, dynamic>{
      'vendor_name': '$name',
      'image_url': '$imgUrl',
    });
    isLoading(false);
  }

  updateProfileName({name}) async {
    // 'vendor_name' is the key the rest of the app reads.
    await Store.saveShop(<String, dynamic>{'vendor_name': '$name'});
    isLoading(false);
  }

  updateProfileImage({imgUrl}) async {
    await Store.saveShop(<String, dynamic>{'image_url': '$imgUrl'});
    isLoading(false);
  }

  /// Changes the password: the current one is checked by signing in again, then
  /// the new one is set. Both steps are awaited and the failure is returned in
  /// words, so the screen can show it instead of it vanishing into a print().
  Future<String?> changeAuthPassword({email, password, newPassword}) async {
    if ('$newPassword'.trim().length < 6) {
      return AuthMessages.weakPassword();
    }
    try {
      await supabase.auth.signInWithPassword(email: '$email', password: '$password');
      await Store.changePassword('$newPassword');
      return null;
    } catch (e) {
      return friendlyAuthError(e);
    }
  }

  updateShop({shopName, shopAddress, shopMobile, shopWebSite, shopDesc}) async {
    await Store.saveShop(<String, dynamic>{
      'shop_name': '$shopName',
      'shop_address': '$shopAddress',
      'shop_mobile': '$shopMobile',
      'shop_website': '$shopWebSite',
      'shop_desc': '$shopDesc',
    });
    isLoading(false);
  }
}
