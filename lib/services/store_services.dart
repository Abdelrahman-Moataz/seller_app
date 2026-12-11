import 'package:emart_seller/const/const.dart';

class StoreServices {
  /// Read the vendor document by its id: the rules only allow vendors/<uid>,
  /// so a query filtered on an 'id' field is refused.
  static Future<DocumentSnapshot<Map<String, dynamic>>> getProfile(String uid) {
    return fireStore.collection(vendorsCollection).doc(uid).get();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String uid) {
    return fireStore
        .collection(chatsCollection)
        .where('toId', isEqualTo: uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getOrders(String uid) {
    // Orders store their vendors in the 'vendors' array. This used to query
    // 'vendor_id', a field orders never have, so a vendor saw no orders at all.
    return fireStore
        .collection(ordersCollection)
        .where('vendors', arrayContains: uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getProducts(String uid) {
    return fireStore
        .collection(productsCollection)
        .where('vendor_id', isEqualTo: uid)
        .snapshots();
  }

  // static getPopularProducts(uid) {
  //   return fireStore
  //       .collection(productsCollection)
  //       .where('vendor_id', isEqualTo: uid)
  //       .orderBy('p_wishlist'.length);
  // }
}
