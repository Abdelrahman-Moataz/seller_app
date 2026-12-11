import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/orders_controller.dart';
import 'package:emart_seller/views/order_screen/order_details.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/store_services.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/text_style.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/dates.dart';
import 'package:emart_seller/l10n/tr.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(OrderController());

    return Scaffold(
      appBar: appBarWidget(orders),
      body: StreamBuilder(
        stream: StoreServices.getOrders(currentUser!.uid),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            // A refused read says so, in words, instead of leaving a blank
            // rectangle under the header.
            return _OrdersNote(
              icon: Icons.cloud_off_rounded,
              text: friendlyDataError(snapshot.error!),
            );
          }
          if (!snapshot.hasData) {
            return loadingIndicator();
          } else {
            var data = snapshot.data!.docs;
            if (data.isEmpty) {
              return _OrdersNote(
                icon: Icons.receipt_long_outlined,
                text: tr('No orders yet!'),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: List.generate(data.length, (index) {
                    return ListTile(
                      onTap: () {
                        Get.to(() => OrderDetails(
                              data: data[index],
                            ));
                      },
                      tileColor: textfieldGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      title: boldText(
                          text: "${data[index]['order_code']}",
                          color: purpleColor),
                      subtitle: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_month,
                                color: fontGrey,
                              ),
                              10.widthBox,
                              boldText(
                                  text: formatDate(data[index]['order_date']),
                                  color: fontGrey),
                            ],
                          ),

                          Row(
                            children: [
                              const Icon(
                                Icons.payment,
                                color: fontGrey,
                              ),
                              10.widthBox,
                              boldText(text: unpaid, color: red),
                            ],
                          ),

                          //normalText(text: "EG 40.0", color: darkGrey),
                        ],
                      ),
                      trailing: boldText(
                        text: "EG ${data[index]['total_amount']}",
                        color: purpleColor,
                        size: 16.0,
                      ),
                    ).box.margin(const EdgeInsets.only(bottom: 4)).make();
                  }),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

/// A named state for the orders list: why it is empty, or why it could not be
/// read. A blank body never means "I do not know".
class _OrdersNote extends StatelessWidget {
  const _OrdersNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: fontGrey),
            12.heightBox,
            normalText(text: text, color: fontGrey),
          ],
        ),
      ),
    );
  }
}
