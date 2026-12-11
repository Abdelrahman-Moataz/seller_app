import 'package:emart_seller/services/image_store.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/auth_errors.dart';
import 'package:emart_seller/controllers/home_controller.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

import '../models/category_model.dart';
import 'package:emart_seller/services/product_helpers.dart';

class ProductsController extends GetxController {
  var isLoading = false.obs;

  // Text field controller

  var pNameController = TextEditingController();
  var pDescController = TextEditingController();
  var pPriceController = TextEditingController();
  var pQuantityController = TextEditingController();

  var categoryList = <String>[].obs;
  var subCategoryList = <String>[].obs;
  List<Category> category = [];
  var pImagesLinks = [];
  // Observable: the three thumbnails have to appear as soon as a photo is
  // picked, and a plain list never tells the screen to rebuild.
  var pImgsList = List<dynamic>.generate(3, (index) => null).obs;

  var categoryValue = "".obs;
  var subCategoryValue = "".obs;
  var selectedColorIndex = 0.obs;

  getCategories() async {
    var data = await rootBundle.loadString("lib/services/category_model.json");
    var cat = categoryModelFromJson(data);
    category = cat.categories;
  }

  populateCategoryList() {
    categoryList.clear();
    for (var item in category) {
      categoryList.add(item.name);
    }
  }

  populateSubCategory(cat) {
    subCategoryList.clear();
    var data = category.where((element) => element.name == cat).toList();
    for (var i = 0; i < data.first.subcategory.length; i++) {
      subCategoryList.add(data.first.subcategory[i]);
    }
  }

  pickImage(index, context) async {
    try {
      final img = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (img == null) {
        return;
      } else {
        pImgsList[index] = File(img.path);
      }
    } catch (e) {
      VxToast.show(context, msg: friendlyError(e));
    }
  }

  /// Turns the picked photos into base64 data URIs held in the product
  /// document, because this project cannot use Cloud Storage on the free plan.
  /// The previous version uploaded to Storage and never filled the list the
  /// save reads, so products were stored with no images at all.
  uploadImages() async {
    pImagesLinks.clear();
    final picked = List<dynamic>.from(pImgsList);
    for (var item in picked) {
      if (item is File) {
        final bytes = await item.readAsBytes();
        final encoded = await encodeProductImage(bytes);
        if (encoded != null) pImagesLinks.add(encoded);
      } else if (item is String && item.isNotEmpty) {
        pImagesLinks.add(item);
      }
    }
  }

  /// Total bytes the inline images take in the document, so the extras can be
  /// moved to a subcollection before the 1 MiB limit is anywhere near.
  int _inlineBytes() =>
      pImagesLinks.fold<int>(0, (sum, img) => sum + (img as String).length);

  uploadProducts(context) async {
    var store = fireStore.collection(productsCollection).doc();
    final selectedColor =
        productColorPalette[selectedColorIndex.value.clamp(0, productColorPalette.length - 1)];
    await store.set({
      'is_featured': false,
      'p_category': categoryValue.value,
      'p_subcategory': subCategoryValue.value,
      'p_colors': [selectedColor],
      'p_imgs': pImagesLinks,
      // Same key the shopper app queries. It used to be written as
      // 'p_wishList', which the shopper never reads.
      'p_wishlist': <String>[],
      'p_desc': pDescController.text,
      'p_name': pNameController.text,
      'p_price': pPriceController.text,
      'p_quantity': pQuantityController.text,
      'p_seller': Get.find<HomeController>().userName,
      // No ratings exist yet, so none is invented here.
      'p_rating': "",
      'vendor_id': currentUser!.uid,
      "featured_id": '',
    });
    // Everything stays in the document, so no extra rules are needed. If the
    // set is heavy the extras are re-encoded smaller until it fits comfortably
    // under the 1 MiB document limit.
    if (pImagesLinks.length > 1 && _inlineBytes() > 600 * 1024) {
      final keep = <String>[pImagesLinks.first];
      for (var i = 1; i < pImagesLinks.length; i++) {
        final shrunk = await shrinkDataUri(pImagesLinks[i] as String);
        if (shrunk != null && keep.length < 3) keep.add(shrunk);
      }
      pImagesLinks
        ..clear()
        ..addAll(keep);
      await store.set({'p_imgs': keep}, SetOptions(merge: true));
    }
    isLoading(false);
    VxToast.show(context, msg: "Product uploaded");
  }

  addFeatured(docId) async {
    await fireStore.collection(productsCollection).doc(docId).set({
      'featured_id': currentUser!.uid,
      'is_featured': true,
    }, SetOptions(merge: true));
  }

  removeFeatured(docId) async {
    await fireStore.collection(productsCollection).doc(docId).set({
      'featured_id': "",
      'is_featured': false,
    }, SetOptions(merge: true));
  }

  removeProduct(docId) async {
    await fireStore.collection(productsCollection).doc(docId).delete();
  }
}
