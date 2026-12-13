import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store.dart';

/// The queries the screens ask for, by the names they have always used.
class StoreServices {
  /// The vendor's own row.
  static Future<Map<String, dynamic>?> getProfile(String uid) async {
    final List<Map<String, dynamic>> rows = await Store.once(
      (db) => db.from('vendors').select().eq('id', uid).limit(1),
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// This vendor's conversations, newest first.
  static Stream<List<Map<String, dynamic>>> getMessages(String uid) =>
      Store.conversations();

  /// The orders that contain one of this shop's line items.
  static Stream<List<Map<String, dynamic>>> getOrders(String uid) =>
      Store.myOrders();

  /// Every review of this shop's products, for the dashboard average.
  static Stream<List<Map<String, dynamic>>> getReviews(String uid) =>
      Store.myReviews();

  /// The reviews of one product, newest first.
  static Stream<List<Map<String, dynamic>>> getProductReviews(String productId) =>
      Store.productReviews(productId);

  static Stream<List<Map<String, dynamic>>> getProducts(String uid) =>
      Store.myProducts();

  /// Moves one order forward. Only the four order-state fields are allowed, and
  /// a refusal is thrown rather than silently ignored.
  static Future<void> setOrderField(String docId, String field, dynamic value) {
    if (docId.isEmpty) {
      return Future<void>.error(StateError('the order has no id'));
    }
    return Store.setOrderField(docId, field, value);
  }
}
