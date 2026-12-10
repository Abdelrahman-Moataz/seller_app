import 'package:emart_seller/const/const.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getUserName();
  }

  var navIndex = 0.obs;
  var userName = "";

  /// The shop name shown on the dashboard.
  ///
  /// Read the vendor document by id: the security rules only allow
  /// vendors/<uid>, so a query filtered on an 'id' field is refused.
  getUserName() async {
    final user = auth.currentUser;
    if (user == null) {
      userName = '';
      return;
    }
    final doc = await fireStore.collection(vendorsCollection).doc(user.uid).get();
    final data = doc.data();
    userName = (data?['vendor_name'] ?? data?['shop_name'] ?? data?['name'] ?? '').toString();
  }
}
