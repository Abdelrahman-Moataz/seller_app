import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/store_api.dart';

class OrderController extends GetxController {
  var orders = <Map<String, dynamic>>[];

  var confirmed = false.obs;
  var paid = false.obs;
  var onDelivery = false.obs;
  var delivered = false.obs;
  var returned = false.obs;

  /// The line items of one order that belong to this shop.
  ///
  /// An order carries every vendor's items in one list, so the vendor filters
  /// them by `vendor_id`. An item written before that field existed has none,
  /// and is shown rather than silently dropped.
  getOrders(data) {
    orders.clear();
    // The seam, so a recorder or a test can stand in for the vendor.
    final String uid = StoreApi.uid() ?? '';
    for (final Map<String, dynamic> item in docMaps(data, 'orders')) {
      final String vendor = docText(item, 'vendor_id');
      if (vendor.isEmpty || vendor == uid) orders.add(item);
    }
  }

  /// Writes one field of the order back, so the change is still there when the
  /// order is opened again. `docId` is the order document's id: the old code
  /// read `data.id` from a plain map, which threw and wrote nothing.
  Future<bool> changeStatus(
      {required String title, required dynamic status, required String docID}) async {
    if (docID.isEmpty) return false;
    try {
      await StoreApi.setOrderField(docID, title, status);
      return true;
    } catch (_) {
      return false;
    }
  }
}
