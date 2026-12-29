import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/delivery.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/store.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// What the shop charges to deliver to each governorate.
///
/// The numbers live in `delivery_zones` and the buyer app reads the same table,
/// so a change here is what the customer pays at checkout the next time they
/// order. Nothing is hardcoded in either app.
class DeliveryPrices extends StatefulWidget {
  /// [initial] is the list to show without asking the database first: a caller
  /// that already holds the prices (or a test) passes it, and the screen skips
  /// the load. The shop's own path leaves it null and reads the table.
  const DeliveryPrices({Key? key, this.initial}) : super(key: key);

  final List<DeliveryZone>? initial;

  @override
  State<DeliveryPrices> createState() => _DeliveryPricesState();
}

class _DeliveryPricesState extends State<DeliveryPrices> {
  List<DeliveryZone> zones = <DeliveryZone>[];
  bool loading = true;
  String? error;
  String? saving;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      zones = widget.initial!;
      loading = false;
      return;
    }
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final List<DeliveryZone> loaded = await Delivery.load();
      if (!mounted) return;
      setState(() {
        zones = loaded;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = friendlyDataError(e);
        loading = false;
      });
    }
  }

  Future<void> _edit(DeliveryZone zone) async {
    final TextEditingController fee = TextEditingController(
        text: zone.fee == zone.fee.roundToDouble()
            ? zone.fee.toInt().toString()
            : zone.fee.toString());
    final TextEditingController days =
        TextEditingController(text: zone.etaDays.toString());

    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: whiteColor,
        shape: const RoundedRectangleBorder(borderRadius: Ordbek.cardRadius),
        title: Text(zone.name,
            style: Ordbek.title.copyWith(fontSize: 17)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: fee,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              decoration: InputDecoration(
                labelText: tr('Delivery price (EGP)'),
                border: const OutlineInputBorder(),
              ),
            ),
            12.heightBox,
            TextField(
              controller: days,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              decoration: InputDecoration(
                labelText: tr('Days to arrive'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr('Save'), style: TextStyle(color: brandColor)),
          ),
        ],
      ),
    );

    if (save != true) {
      fee.dispose();
      days.dispose();
      return;
    }
    final int newFee = int.tryParse(fee.text.trim()) ?? zone.fee.toInt();
    final int newDays = int.tryParse(days.text.trim()) ?? zone.etaDays;
    fee.dispose();
    days.dispose();

    setState(() => saving = zone.code);
    try {
      await Store.saveDeliveryZone(
          code: zone.code, fee: newFee, etaDays: newDays);
      if (!mounted) return;
      setState(() {
        zones = zones
            .map((DeliveryZone z) => z.code == zone.code
                ? DeliveryZone(
                    code: z.code,
                    nameAr: z.nameAr,
                    nameEn: z.nameEn,
                    fee: newFee.toDouble(),
                    etaDays: newDays,
                    active: z.active,
                  )
                : z)
            .toList(growable: false);
        saving = null;
      });
      VxToast.show(context, msg: tr('Delivery price saved'));
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = null);
      VxToast.show(context, msg: friendlyDataError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: boldText(text: tr('Delivery prices'), color: fontGrey, size: 16.0),
      ),
      body: loading
          ? loadingIndicator()
          : error != null
              ? EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: error!,
                  subtitle: tr('Pull down to try again'),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics()),
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: Ordbek.cardRadius),
                        child: Text(
                          tr('The customer sees this price at checkout, added to the total, before the order is placed. Change a governorate here and the next order pays the new price.'),
                          style: Ordbek.caption.copyWith(height: 1.5),
                        ),
                      ),
                      14.heightBox,
                      for (final DeliveryZone zone in zones)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          // Material, not Container: a ListTile paints its
                          // background and ink on the nearest Material, so a
                          // decorated box around it trips the framework's
                          // "splashes may be invisible" assertion.
                          child: Material(
                            color: whiteColor,
                            borderRadius: Ordbek.cardRadius,
                            child: ListTile(
                              onTap: saving == null ? () => _edit(zone) : null,
                              title: Text(zone.name, style: Ordbek.body),
                              subtitle: Text(
                                tr('{days} days to arrive')
                                    .replaceAll('{days}', '${zone.etaDays}'),
                                style: Ordbek.caption,
                              ),
                              trailing: saving == zone.code
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : Text(money(zone.fee),
                                      style: Ordbek.price.copyWith(fontSize: 15)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
