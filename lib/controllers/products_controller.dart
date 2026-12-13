import 'package:emart_seller/services/image_store.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/auth_errors.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/store.dart';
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

  /// Uploads the picked photos to the product-images bucket and keeps their
  /// URLs, which is what the row stores now.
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

  uploadProducts(context) async {
    final selectedColor =
        productColorPalette[selectedColorIndex.value.clamp(0, productColorPalette.length - 1)];
    try {
      // One insert, through the guard: the policy requires vendor_id to be the
      // signed-in shop, and a refusal is thrown instead of quietly saving
      // nothing.
      await Store.createProduct(<String, dynamic>{
        'is_featured': false,
        'p_category': categoryValue.value,
        'p_subcategory': subCategoryValue.value,
        // The palette holds ARGB ints, which do not fit in a Postgres integer.
        'p_colors': <int>[selectedColor],
        'p_imgs': pImagesLinks,
        // Same key the shopper app queries.
        'p_wishlist': <String>[],
        'p_desc': pDescController.text,
        'p_name': pNameController.text,
        'p_price': pPriceController.text,
        'p_quantity': pQuantityController.text,
        'p_seller': Get.find<HomeController>().userName,
        // No ratings exist yet, so none is invented here.
        'p_rating': '',
        'featured_id': '',
      });
      VxToast.show(context, msg: "Product uploaded");
    } catch (e) {
      VxToast.show(context, msg: friendlyDataError(e));
    } finally {
      isLoading(false);
    }
  }

  addFeatured(docId) async {
    try {
      await Store.updateProduct('$docId', <String, dynamic>{
        'featured_id': '${currentUser?.uid ?? ''}',
        'is_featured': true,
      });
    } catch (e) {
      // ignore: avoid_print
      print('feature: $e');
    }
  }

  removeFeatured(docId) async {
    try {
      await Store.updateProduct('$docId', <String, dynamic>{
        'featured_id': '',
        'is_featured': false,
      });
    } catch (e) {
      // ignore: avoid_print
      print('feature: $e');
    }
  }

  removeProduct(docId) async {
    try {
      await Store.deleteProduct('$docId');
    } catch (e) {
      // ignore: avoid_print
      print('remove product: $e');
    }
  }
}
