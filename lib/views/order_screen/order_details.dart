import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/orders_controller.dart';
import 'package:emart_seller/widgets/our_button.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:intl/intl.dart' as intl;

import 'componens/order_place.dart';
import 'package:emart_seller/services/dates.dart';

class OrderDetails extends StatefulWidget {
  final dynamic data;
  const OrderDetails({Key? key, this.data}) : super(key: key);

  @override
  State<OrderDetails> createState() => _OrderDetailsState();
}

class _OrderDetailsState extends State<OrderDetails> {
  var controller = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    controller.getOrders(widget.data);
    controller.confirmed.value = widget.data['order_confirmed'];
    controller.paid.value = widget.data['payment_status'] == "paid";
    controller.onDelivery.value = widget.data['order_on_delivery'];
    controller.delivered.value = widget.data['order_delivered'];
    controller.returned.value = widget.data['order_returned'] ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back,
              color: darkGrey,
            ),
          ),
          title: boldText(text: orderDetails, color: fontGrey, size: 16.0),
        ),
        bottomNavigationBar: Visibility(
          visible: !controller.confirmed.value,
          child: SizedBox(
            height: 60,
            width: context.screenWidth,
            child: ourButton(
                color: green,
                onPress: () {
                  controller.confirmed(true);
                  controller.changeStatus(
                      title: "order_confirmed",
                      status: true,
                      docID: widget.data.id);
                },
                title: tr("Confirm Order")),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                /// Order Delivery section

                Visibility(
                  visible: controller.confirmed.value,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      boldText(
                          text: tr("Order status"), color: fontGrey, size: 16.0),
                      SwitchListTile(
                        activeColor: green,
                        value: true,
                        onChanged: (value) {},
                        title: boldText(text: tr("Placed"), color: fontGrey),
                      ),
                      SwitchListTile(
                        activeColor: green,
                        value: controller.confirmed.value,
                        onChanged: (value) {
                          controller.confirmed.value = value;
                        },
                        title: boldText(text: tr("Confirmed"), color: fontGrey),
                      ),
                      SwitchListTile(
                        activeColor: green,
                        value: controller.onDelivery.value,
                        onChanged: (value) {
                          controller.onDelivery.value = value;
                          controller.changeStatus(
                              title: "order_on_delivery",
                              status: value,
                              docID: widget.data.id);
                        },
                        title: boldText(text: tr("On Delivery"), color: fontGrey),
                      ),
                      SwitchListTile(
                        activeColor: green,
                        value: controller.delivered.value,
                        onChanged: (value) {
                          controller.delivered.value = value;
                          controller.changeStatus(
                              title: "order_delivered",
                              status: value,
                              docID: widget.data.id);
                        },
                        title: boldText(text: tr("Delivered"), color: fontGrey),
                      ),
                      SwitchListTile(
                        activeColor: green,
                        value: controller.returned.value,
                        onChanged: (value) {
                          controller.returned.value = value;
                          controller.changeStatus(
                              title: "order_returned",
                              status: value,
                              docID: widget.data.id);
                        },
                        title: boldText(
                            text: tr("Returned"), color: fontGrey),
                      ),
                      SwitchListTile(
                        activeColor: green,
                        value: controller.paid.value,
                        onChanged: (value) {
                          controller.paid.value = value;
                          controller.changeStatus(
                              title: "payment_status",
                              status: value ? "paid" : "unpaid",
                              docID: widget.data.id);
                        },
                        title: boldText(
                            text: tr("Cash collected (paid)"), color: fontGrey),
                      ),
                    ],
                  )
                      .box
                      .padding(const EdgeInsets.all(8))
                      .outerShadowSm
                      .white
                      .border(color: lightGrey)
                      .roundedSM
                      .make(),
                ),

                /// Order details section
                Column(
                  children: [
                    orderPlaceDetails(
                        d1: "${widget.data['order_code']}",
                        d2: "${widget.data}['shipping_method']",
                        title1: "Order Code",
                        title2: "Shipping method"),
                    orderPlaceDetails(
                        //d1: DateTime.now(),
                        d1: formatDate(widget.data['order_date']),
                        d2: widget.data['payment_method'] ?? "Cash on Delivery",
                        title1: "Order Date",
                        title2: "Payment method"),
                    orderPlaceDetails(
                        d1: widget.data['payment_status'] ?? "Unpaid",
                        d2: 'order placed',
                        title1: "Payment Status",
                        title2: "Delivery Status"),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //tr("Shipping Address").text.fontFamily(semibold).make(),
                              boldText(
                                  text: tr("Shipping Address"), color: purpleColor),
                              "${widget.data['order_by_name']}".text.make(),
                              "${widget.data['order_by_email']}".text.make(),
                              "${widget.data['order_by_address']}".text.make(),
                              "${widget.data['order_by_city']}".text.make(),
                              "${widget.data['order_by_state']}".text.make(),
                              "${widget.data['order_by_phone']}".text.make(),
                              "${widget.data['order_by_postalCode']}"
                                  .text
                                  .make(),
                            ],
                          ),
                          SizedBox(
                            width: 130,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                boldText(
                                    text: tr("Total Amount"), color: purpleColor),
                                boldText(
                                    text: "EG ${widget.data['total_amount']}",
                                    color: red,
                                    size: 16.0),
                                // tr("Total Amount").text.fontFamily(semibold).make(),
                                // "${data['total_amount']}".text.color(redColor).fontFamily(bold).make(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                )
                    .box
                    .outerShadowSm
                    .white
                    .border(color: lightGrey)
                    .roundedSM
                    .make(),
                const Divider(),
                10.heightBox,
                boldText(text: "Ordered Products", color: fontGrey, size: 16.0),
                10.heightBox,
                ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  children: List.generate(controller.orders.length, (index) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        orderPlaceDetails(
                            title1: "${controller.orders[index]['title']}",
                            title2: "EG ${controller.orders[index]['tPrice']}",
                            d1: "${controller.orders[index]['qty']}x",
                            d2: "Refundable"),
                        // A product sold without a colour has none to show, and
                        // Color(null) would throw and take the whole screen down.
                        if (controller.orders[index]['color'] is int)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              width: 30,
                              height: 20,
                              color: Color(controller.orders[index]['color']),
                            ),
                          ),
                        const Divider(),
                      ],
                    );
                  }).toList(),
                )
                    .box
                    .outerShadowMd
                    .white
                    .margin(const EdgeInsets.only(bottom: 4))
                    .make(),
                20.heightBox,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
