import 'package:emart_seller/const/const.dart';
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
      _productsFromFirestore;

  static Stream<List<Map<String, dynamic>>> Function(String uid) orders =
      _ordersFromFirestore;

  static Stream<List<Map<String, dynamic>>> Function(String uid) reviews =
      _reviewsFromFirestore;

  /// This vendor's conversations, newest first, each with its document id.
  static Stream<List<Map<String, dynamic>>> Function(String uid) messages =
      _messagesFromFirestore;

  /// One field of one order, written back. A recorder or a test replaces this
  /// so moving an order forward can be checked without a database.
  static Future<void> Function(String docId, String field, dynamic value)
      setOrderField = StoreServices.setOrderField;

  /// The vendor's own document.
  static Future<dynamic> Function(String uid) profile =
      (String uid) => StoreServices.getProfile(uid);

  static List<Map<String, dynamic>> toDocs(dynamic snapshot) {
    final List<Map<String, dynamic>> out = [];
    if (snapshot is QuerySnapshot) {
      for (final doc in snapshot.docs) {
        final data = Map<String, dynamic>.from(doc.data() as Map);
        data['_id'] = doc.id;
        out.add(data);
      }
    }
    return out;
  }

  static Stream<List<Map<String, dynamic>>> _productsFromFirestore(String uid) =>
      StoreServices.getProducts(uid).map<List<Map<String, dynamic>>>(toDocs);

  static Stream<List<Map<String, dynamic>>> _ordersFromFirestore(String uid) =>
      StoreServices.getOrders(uid).map<List<Map<String, dynamic>>>(toDocs);

  static Stream<List<Map<String, dynamic>>> _reviewsFromFirestore(String uid) =>
      StoreServices.getReviews(uid).map<List<Map<String, dynamic>>>(toDocs);

  static Stream<List<Map<String, dynamic>>> _messagesFromFirestore(String uid) =>
      StoreServices.getMessages(uid);
}
