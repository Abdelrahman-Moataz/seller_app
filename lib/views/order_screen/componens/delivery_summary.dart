import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/delivery.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:flutter/material.dart';

/// Where the order goes and what delivery was charged for it.
///
/// Both were written on the order when the customer placed it, so this stays
/// right after the shop changes its prices. Orders placed before delivery
/// existed carry neither field and say "not charged" rather than a wrong fee.
class DeliverySummaryCard extends StatelessWidget {
  const DeliverySummaryCard({Key? key, required this.order}) : super(key: key);

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final String governorate =
        governorateLabel(docText(order, 'delivery_governorate'));
    final int delivery = moneyValue(docField(order, 'delivery_fee'));
    final int total = moneyValue(docField(order, 'total_amount'));
    final int subtotal = moneyValue(docField(order, 'subtotal'));
    final int items = subtotal > 0 ? subtotal : (total - delivery);

    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: Ordbek.cardRadius,
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          boldText(text: tr('Delivery'), color: fontGrey, size: 16.0),
          8.heightBox,
          Row(
            children: <Widget>[
              Icon(Icons.location_on_outlined, size: 18, color: brandColor),
              6.widthBox,
              Expanded(
                child: Text(
                  governorate.isEmpty
                      ? tr('No governorate on this order')
                      : governorate,
                  textDirection: governorate.isEmpty
                      ? null
                      : lineDirection(governorate),
                  style: Ordbek.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          10.heightBox,
          _row(tr('Items'), money(items)),
          _row(
            tr('Delivery fee'),
            delivery > 0 ? money(delivery) : tr('Not charged'),
            highlight: delivery > 0,
          ),
          const Divider(height: 16),
          _row(tr('Total Amount'), money(total), bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {bool bold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: bold
                  ? Ordbek.title.copyWith(fontSize: 15)
                  : Ordbek.body.copyWith(fontSize: 14, color: fontGrey),
            ),
          ),
          Text(
            value,
            style: bold
                ? Ordbek.price.copyWith(fontSize: 17)
                : Ordbek.body.copyWith(
                    fontSize: 14,
                    color: highlight ? brandColor : inkColor,
                    fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Latin and numeric lines read left to right; Arabic lines right to left.
TextDirection lineDirection(String text) {
  final bool hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  return hasArabic ? TextDirection.rtl : TextDirection.ltr;
}
