import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/orders_controller.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/dates.dart';
import 'package:emart_seller/services/delivery.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/write_guard.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/widgets/text_style.dart';

import 'package:emart_seller/views/messages_screen/chat_screen.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'componens/order_place.dart';
import 'componens/delivery_summary.dart';

/// One order, from the shop's side.
///
/// Every value is read through the tolerant readers in services/doc.dart: an
/// order can carry a missing field, a date stored as text, a price stored as
/// text or no line items at all, and none of those may take the screen down.
///
/// Moving the order forward writes the single changed field back to the
/// document, so the state survives a reopen. The old code wrote nothing: it
/// passed `data.id` from a plain map, which threw before the write.
class OrderDetails extends StatefulWidget {
  final dynamic data;

  const OrderDetails({Key? key, this.data}) : super(key: key);

  @override
  State<OrderDetails> createState() => _OrderDetailsState();
}

class _OrderDetailsState extends State<OrderDetails> {
  final OrderController controller = Get.put(OrderController());

  late final Map<String, dynamic>? order;
  late final String docId;

  bool placed = false;
  bool confirmed = false;
  bool onDelivery = false;
  bool delivered = false;
  bool returned = false;
  bool paid = false;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    order = docData(widget.data);
    docId = docText(widget.data, '_id');
    placed = docFlag(widget.data, 'order_placed');
    confirmed = docFlag(widget.data, 'order_confirmed');
    onDelivery = docFlag(widget.data, 'order_on_delivery');
    delivered = docFlag(widget.data, 'order_delivered');
    returned = docFlag(widget.data, 'order_returned');
    paid = docText(widget.data, 'payment_status').toLowerCase() == 'paid';
    controller.getOrders(widget.data);
  }

  /// Writes one field, and puts the switch back where it was if the write is
  /// refused, so the screen never shows a state the database does not hold.
  Future<void> _set(String field, dynamic value, VoidCallback revert) async {
    if (busy) return;
    setState(() => busy = true);
    final bool ok = await controller.changeStatus(
        title: field, status: value, docID: docId);
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) {
      revert();
      setState(() {});
      VxToast.show(context, msg: tr('That change could not be saved'));
    }
  }

  /// Starts (or finds) the conversation with the shopper who placed the order.
  Future<void> _messageShopper(BuildContext context) async {
    final Map<String, dynamic>? o = order;
    if (o == null) return;
    final String buyer = docText(o, 'order_by');
    if (buyer.isEmpty) {
      VxToast.show(context, msg: tr('This order has no shopper attached'));
      return;
    }
    try {
      // open_chat is idempotent and derives the id from the pair, so this
      // finds the conversation if the shopper already started one.
      final String chatId = await guardedRpc<String>(
        () async {
          final dynamic id = await supabase.rpc('open_chat', params: <String, dynamic>{
            'p_friend': buyer,
            'p_friend_name': docText(o, 'order_by_name', fallback: tr('Shopper')),
            'p_sender_name': docText(o, 'order_by_name'),
          });
          return id == null ? null : '$id';
        },
        what: 'open a conversation with the shopper',
      );
      Get.to(() => ChatScreen(),
          arguments: <String>[
            chatId,
            docText(o, 'order_by_name', fallback: tr('Shopper')),
          ]);
    } catch (error) {
      VxToast.show(context, msg: friendlyDataError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return Scaffold(
        backgroundColor: surfaceColor,
        appBar: AppBar(title: boldText(text: orderDetails, size: 16.0)),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: tr('This order could not be read'),
          subtitle: tr('Go back and open it again'),
        ),
      );
    }
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: boldText(text: orderDetails, color: fontGrey, size: 16.0),
        actions: <Widget>[
          IconButton(
            tooltip: tr('Message the shopper'),
            onPressed: () => _messageShopper(context),
            icon: Icon(Icons.chat_bubble_outline, color: inkColor),
          ),
        ],
      ),
      bottomNavigationBar: confirmed
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: busy
                      ? null
                      : () {
                          final bool before = confirmed;
                          setState(() => confirmed = true);
                          _set('order_confirmed', true,
                              () => confirmed = before);
                        },
                  child: Text(tr('Confirm Order'),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const BouncingScrollPhysics(),
        children: [
          _statusCard(),
          14.heightBox,
          _detailsCard(),
          14.heightBox,
          DeliverySummaryCard(order: order!),
          14.heightBox,
          _itemsCard(),
        ],
      ),
    );
  }

  Widget _statusCard() {
    // Material, not Container: a ListTile paints its background and its ink
    // splashes on the nearest Material, so a plain decorated box around it
    // trips the framework's own "splashes may be invisible" assertion.
    return Material(
      color: whiteColor,
      borderRadius: Ordbek.cardRadius,
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: boldText(text: tr('Order status'), color: fontGrey, size: 16.0),
          ),
          ListTile(
            dense: true,
            leading: Icon(
              placed ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: placed ? brandColor : fontGrey,
              size: 20,
            ),
            title: Text(tr('Placed'),
                style: Ordbek.body.copyWith(
                    color: placed ? inkColor : fontGrey,
                    fontWeight: FontWeight.w600)),
          ),
          _switchRow(tr('Confirmed'), confirmed, (bool v) {
            final bool before = confirmed;
            setState(() => confirmed = v);
            _set('order_confirmed', v, () => confirmed = before);
          }),
          _switchRow(tr('On Delivery'), onDelivery, (bool v) {
            final bool before = onDelivery;
            setState(() => onDelivery = v);
            _set('order_on_delivery', v, () => onDelivery = before);
          }),
          _switchRow(tr('Delivered'), delivered, (bool v) {
            final bool before = delivered;
            setState(() => delivered = v);
            _set('order_delivered', v, () => delivered = before);
          }),
          _switchRow(tr('Returned'), returned, (bool v) {
            final bool before = returned;
            setState(() => returned = v);
            _set('order_returned', v, () => returned = before);
          }),
          _switchRow(tr('Cash collected (paid)'), paid, (bool v) {
            final bool before = paid;
            setState(() => paid = v);
            _set('payment_status', v ? 'paid' : 'unpaid', () => paid = before);
          }),
        ],
      ),
      ),
    );
  }

  Widget _switchRow(String label, bool value, ValueChanged<bool>? onChanged) {
    return SwitchListTile(
      dense: true,
      activeColor: brandColor,
      value: value,
      onChanged: onChanged == null || busy ? null : onChanged,
      title: Text(
        label,
        style: Ordbek.body.copyWith(
          color: onChanged == null ? fontGrey : inkColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _detailsCard() {
    final String date = formatDate(docField(order, 'order_date'));
    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: Ordbek.cardRadius,
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          orderPlaceDetails(
            d1: docText(order, 'order_code', fallback: tr('No code')),
            d2: docText(order, 'shipping_method', fallback: tr('Not set')),
            title1: tr('Order Code'),
            title2: tr('Shipping method'),
          ),
          orderPlaceDetails(
            d1: date.isEmpty ? tr('No date') : date,
            d2: docText(order, 'payment_method', fallback: tr('Not set')),
            title1: tr('Order Date'),
            title2: tr('Payment method'),
          ),
          orderPlaceDetails(
            d1: tr(docText(order, 'payment_status', fallback: 'Unpaid')),
            d2: _deliveryStatus(),
            title1: tr('Payment Status'),
            title2: tr('Delivery Status'),
          ),
          _addressRow(),
        ],
      ),
    );
  }

  String _deliveryStatus() {
    if (delivered) return tr('Delivered');
    if (onDelivery) return tr('On Delivery');
    if (confirmed) return tr('Confirmed');
    if (placed) return tr('Placed');
    return tr('Not set');
  }

  Widget _addressRow() {
    final List<String> lines = <String>[
      docText(order, 'order_by_name'),
      docText(order, 'order_by_email'),
      docText(order, 'order_by_address'),
      docText(order, 'order_by_city'),
      docText(order, 'order_by_state'),
      docText(order, 'order_by_phone'),
      docText(order, 'order_by_postalCode'),
    ].where((String line) => line.isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                boldText(text: tr('Shipping Address'), color: fontGrey),
                4.heightBox,
                if (lines.isEmpty)
                  Text(tr('Not set'), style: Ordbek.body)
                else
                  for (final String line in lines)
                    Text(
                      line,
                      // A Latin address inside an Arabic page reads backwards
                      // unless its own direction is stated.
                      textDirection: _lineDirection(line),
                      style: Ordbek.body,
                    ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              boldText(text: tr('Total Amount'), color: fontGrey),
              4.heightBox,
              Text(money(docField(order, 'total_amount', fallback: 0)),
                  style: Ordbek.price),
            ],
          ),
        ],
      ),
    );
  }

  Widget _itemsCard() {
    final List<Map<String, dynamic>> items = controller.orders;
    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: Ordbek.cardRadius,
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: boldText(text: tr('Ordered Products'), color: fontGrey, size: 16.0),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: Text(tr('No products in this order'), style: Ordbek.body),
            )
          else
            for (final Map<String, dynamic> item in items) ...<Widget>[
              orderPlaceDetails(
                title1: docText(item, 'title', fallback: tr('Product')),
                title2: money(docField(item, 'tPrice', fallback: 0)),
                d1: '${docField(item, 'qty', fallback: 1)}x',
                d2: tr('Refundable'),
              ),
              const Divider(height: 8),
            ],
        ],
      ),
    );
  }
}

/// Latin and numeric lines read left to right; Arabic lines right to left.
TextDirection _lineDirection(String text) {
  final bool hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  return hasArabic ? TextDirection.rtl : TextDirection.ltr;
}
