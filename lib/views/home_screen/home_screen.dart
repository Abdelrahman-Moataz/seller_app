import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/product_screen/product_details.dart';
import 'package:emart_seller/widgets/dashboard_button.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:intl/intl.dart' as intl;

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: boldText(text: dashBoard, color: fontGrey, size: 16.0),
        actions: [
          Center(
            child: boldText(
              text: intl.DateFormat('EEE, MMM d, ' 'yy').format(DateTime.now()),
              color: purpleColor,
            ),
          ),
          10.widthBox,
        ],
      ),
      body: StreamBuilder(
        stream: StoreServices.getProducts(currentUser!.uid),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return loadingIndicator();
          final data = snapshot.data!.docs;
          return StreamBuilder(
            stream: StoreServices.getOrders(currentUser!.uid),
            builder: (context, AsyncSnapshot<QuerySnapshot> orderSnapshot) {
              final orders = orderSnapshot.hasData
                  ? orderSnapshot.data!.docs
                  : const <QueryDocumentSnapshot>[];

              // Every number on this screen is counted from the store's own
              // documents. The previous version printed fixed placeholders.
              final delivered =
                  orders.where((o) => o['order_delivered'] == true).toList();
              final sales = delivered.fold<int>(
                  0, (sum, o) => sum + _asInt(o['total_amount']));
              final ratings =
                  data.map((p) => ratingOf(p)).whereType<double>().toList();
              final rating = ratings.isEmpty
                  ? "-"
                  : (ratings.reduce((a, b) => a + b) / ratings.length)
                      .toStringAsFixed(1);

              // Orders the buyer placed but the shop has not confirmed yet.
              // The stream above is live, so this count updates on its own and
              // the seller sees a new order without pulling to refresh.
              final newOrders = orders
                  .where((o) => o['order_placed'] == true && o['order_confirmed'] != true)
                  .length;

              final popular = data.where((p) => wishCountOf(p) > 0).toList()
                ..sort((a, b) => wishCountOf(b).compareTo(wishCountOf(a)));

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (newOrders > 0) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: purpleColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.notifications_active,
                                color: white, size: 18),
                            8.widthBox,
                            boldText(
                                text: "$newOrders ${tr("New orders")}",
                                color: white,
                                size: 14.0),
                          ],
                        ),
                      ),
                      10.heightBox,
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        dashboardButton(context,
                            title: products,
                            count: "${data.length}",
                            icon: icProducts),
                        dashboardButton(context,
                            title: orders,
                            count: "${orders.length}",
                            icon: icOrder),
                      ],
                    ),
                    10.heightBox,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        dashboardButton(context,
                            title: rating, count: rating, icon: icStar),
                        dashboardButton(context,
                            title: totalSales,
                            count: "EG $sales",
                            icon: icOrder),
                      ],
                    ),
                    10.heightBox,
                    const Divider(),
                    10.heightBox,
                    boldText(text: popular, color: fontGrey, size: 16.0),
                    20.heightBox,
                    Expanded(
                      child: popular.isEmpty
                          ? Center(
                              child: normalText(
                                  text: tr("No wishlisted products yet"),
                                  color: fontGrey),
                            )
                          : ListView(
                              physics: const BouncingScrollPhysics(),
                              children: List.generate(
                                popular.length,
                                (index) => ListTile(
                                  onTap: () {
                                    Get.to(() => ProductDetails(
                                          data: popular[index],
                                        ));
                                  },
                                  leading: productImage(popular[index],
                                      width: 100, height: 100),
                                  title: boldText(
                                      text: "${popular[index]['p_name']}",
                                      color: fontGrey),
                                  subtitle: normalText(
                                      text:
                                          "EG ${popular[index]['p_price']}",
                                      color: fontGrey),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse("${value ?? ''}") ?? 0;
  }
}
