import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getUserName();
  }

  var navIndex = 0.obs;
  var userName = "";

  /// The shop name shown on the dashboard, read from this shop's own row.
  getUserName() async {
    final user = signedInUser;
    if (user == null) {
      userName = '';
      return;
    }
    try {
      final Map<String, dynamic>? shop = await Store.myShopOnce();
      if (shop == null) {
        userName = '';
        return;
      }
      userName = (shop['vendor_name'] ?? shop['shop_name'] ?? shop['name'] ?? '')
          .toString();
    } catch (_) {
      userName = '';
    }
  }
}
