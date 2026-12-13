import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/orders_controller.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/dates.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/views/order_screen/order_details.dart';
import 'package:emart_seller/widgets/appbar_widget.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';

/// What shoppers ordered, newest first. Keeps the shape of the list while the
/// shop answers, says why it is empty when it is, and opens an order the same
/// way everything else opens in this app.
class OrderScreen extends StatefulWidget {
  const OrderScreen({Key? key}) : super(key: key);

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  // Built once. A stream created inside build() is resubscribed on every
  // frame, so the list never settles and the screen sits on its skeleton -
  // which is what "the orders tab gives me nothing" looked like.
  late final Stream<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    Get.put(OrderController());
    _orders = StoreApi.orders(StoreApi.uid() ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: appBarWidget(orders),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _orders,
        builder: (BuildContext context,
            AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: friendlyDataError(snapshot.error!),
              subtitle: tr('Pull down to try again'),
            );
          }
          if (!snapshot.hasData) return const ListSkeleton(rows: 4);
          final List<Map<String, dynamic>> data = snapshot.data!;
          if (data.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: tr('No orders yet!'),
              subtitle: tr('Orders land here as soon as a shopper checks out.'),
            );
          }
          return RefreshIndicator(
            color: brandColor,
            onRefresh: () async {
              await Future<void>.delayed(const Duration(milliseconds: 500));
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: ListView.builder(
                key: const ValueKey<String>('orders'),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: data.length,
                itemBuilder: (context, index) => _row(context, data[index]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, Map<String, dynamic> order) {
    final String code = docText(order, 'order_code', fallback: tr('No code'));
    final String total = money(docField(order, 'total_amount', fallback: 0));
    final String date = formatDate(docField(order, 'order_date'));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PressCard(
        onTap: () => Get.to(() => OrderDetails(data: order)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: brandSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.receipt_long_rounded,
                  color: brandColor, size: 20),
            ),
            12.widthBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Ordbek.body.copyWith(
                        color: inkColor, fontWeight: FontWeight.w700),
                  ),
                  4.heightBox,
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded,
                          color: fontGrey, size: 14),
                      6.widthBox,
                      Text(
                        date.isEmpty ? tr('No date') : date,
                        style: Ordbek.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            10.widthBox,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(total, style: Ordbek.price),
                4.heightBox,
                Text(
                  _status(order),
                  style: Ordbek.caption.copyWith(
                      color: docFlag(order, 'order_delivered')
                          ? brandColor
                          : fontGrey,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The order's own state, never an assumed one.
  String _status(Map<String, dynamic> order) {
    if (docFlag(order, 'order_returned')) return tr('Returned');
    if (docFlag(order, 'order_delivered')) return tr('Delivered');
    if (docFlag(order, 'order_on_delivery')) return tr('On Delivery');
    if (docFlag(order, 'order_confirmed')) return tr('Confirmed');
    if (docFlag(order, 'order_placed')) return tr('Placed');
    return tr('Not set');
  }
}
