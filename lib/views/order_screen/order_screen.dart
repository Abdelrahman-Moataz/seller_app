import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/orders_controller.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/data_errors.dart';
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
class OrderScreen extends StatelessWidget {
  const OrderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(OrderController());

    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: appBarWidget(orders),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: StoreApi.orders(StoreApi.uid() ?? ''),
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
    final String code = '${order['order_code'] ?? ''}';
    final String total = money(order['total_amount']);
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
                        formatDate(order['order_date']),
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
                  tr('Unpaid'),
                  style: Ordbek.caption.copyWith(
                      color: red, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
