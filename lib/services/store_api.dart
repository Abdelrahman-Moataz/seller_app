import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store.dart';
import 'package:emart_seller/services/store_services.dart';

/// Where the dashboard gets its data.
///
/// The app points this at Firestore. Widget tests replace the functions with
/// plain in-memory data so the screen after sign-in can be pumped without a
/// Firebase app.
class StoreApi {
  /// The signed-in vendor's id.
  static String? Function() uid = () => signedInUser?.uid;

  static Stream<List<Map<String, dynamic>>> Function(String uid) products =
      StoreServices.getProducts;

  static Stream<List<Map<String, dynamic>>> Function(String uid) orders =
      StoreServices.getOrders;

  static Stream<List<Map<String, dynamic>>> Function(String uid) reviews =
      StoreServices.getReviews;

  /// This vendor's conversations, newest first, each with its id.
  static Stream<List<Map<String, dynamic>>> Function(String uid) messages =
      StoreServices.getMessages;

  /// One field of one order, written back. A recorder or a test replaces this
  /// so moving an order forward can be checked without a database.
  static Future<void> Function(String docId, String field, dynamic value)
      setOrderField = StoreServices.setOrderField;

  /// The vendor's own document.
  static Future<dynamic> Function(String uid) profile =
      (String uid) => StoreServices.getProfile(uid);

  /// Rows as the plain maps the widgets draw, each with its id in `_id`.
  static List<Map<String, dynamic>> toDocs(dynamic data) => Store.rows(data);
}
