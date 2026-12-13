import 'dart:async';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/dates.dart';

class StoreServices {
  /// Read the vendor document by its id: the rules only allow vendors/<uid>,
  /// so a query filtered on an 'id' field is refused.
  static Future<DocumentSnapshot<Map<String, dynamic>>> getProfile(String uid) {
    return fireStore.collection(vendorsCollection).doc(uid).get();
  }

  /// This vendor's conversations, newest first, as plain maps with their id.
  ///
  /// A chat document carries `fromId` and `toId`, and both change as the two
  /// sides write: the shopper opens the conversation with the vendor in `toId`,
  /// and once the vendor replies the vendor's id is in `fromId`. A query on
  /// `toId` alone therefore dropped every conversation the shop had answered,
  /// which is why the messages screen looked empty. Both sides are listened to
  /// and merged, so a conversation shows up whichever side wrote last.
  static Stream<List<Map<String, dynamic>>> getMessages(String uid) {
    final chats = fireStore.collection(chatsCollection);
    return _mergeDocs(<Stream<QuerySnapshot<Map<String, dynamic>>>>[
      chats.where('toId', isEqualTo: uid).snapshots(),
      chats.where('fromId', isEqualTo: uid).snapshots(),
    ]);
  }

  /// Merges several document streams into one list, keyed by document id.
  static Stream<List<Map<String, dynamic>>> _mergeDocs(
      List<Stream<QuerySnapshot<Map<String, dynamic>>>> streams) {
    late StreamController<List<Map<String, dynamic>>> controller;
    final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> subs =
        <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
    final List<List<Map<String, dynamic>>> parts =
        List<List<Map<String, dynamic>>>.filled(
            streams.length, const <Map<String, dynamic>>[],
            growable: true);

    void emit() {
      final Map<String, Map<String, dynamic>> byId =
          <String, Map<String, dynamic>>{};
      for (final List<Map<String, dynamic>> part in parts) {
        for (final Map<String, dynamic> doc in part) {
          byId['${doc['_id']}'] = doc;
        }
      }
      final List<Map<String, dynamic>> out = byId.values.toList();
      out.sort((Map<String, dynamic> a, Map<String, dynamic> b) {
        final DateTime? da = asDateTime(a['created_on']);
        final DateTime? db = asDateTime(b['created_on']);
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
      controller.add(out);
    }

    controller = StreamController<List<Map<String, dynamic>>>(
      onListen: () {
        for (int i = 0; i < streams.length; i++) {
          final int index = i;
          subs.add(streams[i].listen(
            (QuerySnapshot<Map<String, dynamic>> snap) {
              final List<Map<String, dynamic>> docs = <Map<String, dynamic>>[];
              for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
                  in snap.docs) {
                final Map<String, dynamic> data =
                    Map<String, dynamic>.from(doc.data());
                data['_id'] = doc.id;
                docs.add(data);
              }
              parts[index] = docs;
              emit();
            },
            onError: controller.addError,
          ));
        }
      },
      onCancel: () async {
        for (final StreamSubscription<QuerySnapshot<Map<String, dynamic>>> sub
            in subs) {
          await sub.cancel();
        }
      },
    );
    return controller.stream;
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getOrders(String uid) {
    // Orders store their vendors in the 'vendors' array, which the shopper app
    // fills from the cart. This used to query 'vendor_id', a field orders never
    // have, so a vendor saw no orders at all.
    return fireStore
        .collection(ordersCollection)
        .where('vendors', arrayContains: uid)
        .snapshots();
  }

  /// Every review of this vendor's products, for the dashboard average.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getReviews(String uid) {
    return fireStore
        .collection(reviewsCollection)
        .where('vendor_id', isEqualTo: uid)
        .snapshots();
  }

  /// The reviews of one product, newest first.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getProductReviews(
      String productId) {
    return fireStore
        .collection(reviewsCollection)
        .where('product_id', isEqualTo: productId)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getProducts(String uid) {
    return fireStore
        .collection(productsCollection)
        .where('vendor_id', isEqualTo: uid)
        .snapshots();
  }

  /// Moves one order forward: a single field, merged into the document so
  /// nothing else the shopper wrote is touched.
  static Future<void> setOrderField(String docId, String field, dynamic value) {
    if (docId.isEmpty) {
      return Future<void>.error(StateError('the order has no document id'));
    }
    return fireStore
        .collection(ordersCollection)
        .doc(docId)
        .set(<String, dynamic>{field: value}, SetOptions(merge: true));
  }
}
