import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';

/// Changing what a product costs, how many are left and which colours it comes
/// in.
///
/// It is a screen rather than a sheet because a sheet over the product page
/// answered nothing when it was tapped on the phone: the fields were there but
/// the save never reached the row. A plain screen with one save bar at the
/// bottom is the shape the rest of the app already uses, and it can be tested.
class EditProductScreen extends StatefulWidget {
  const EditProductScreen({Key? key, required this.product}) : super(key: key);

  final Map<String, dynamic> product;

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late final TextEditingController price;
  late final TextEditingController stock;
  late final List<int> colours;
  late final String id;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    final Map<String, dynamic> p = widget.product;
    id = '${p['_id'] ?? p['id'] ?? ''}';
    price = TextEditingController(text: '${p['p_price'] ?? ''}');
    stock = TextEditingController(text: '${p['p_quantity'] ?? ''}');
    colours = List<int>.from(productColors(p));
  }

  @override
  void dispose() {
    price.dispose();
    stock.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || id.isEmpty) return;
    setState(() => busy = true);
    try {
      await Store.updateProduct(id, <String, dynamic>{
        'p_price': price.text.trim(),
        'p_quantity': stock.text.trim(),
        'p_colors': colours,
      });
      if (!mounted) return;
      VxToast.show(context, msg: tr('Saved'));
      Get.back();
    } catch (error) {
      if (!mounted) return;
      setState(() => busy = false);
      VxToast.show(context, msg: friendlyDataError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_rounded, color: inkColor),
        ),
        title: Text(tr('Edit product'),
            style: Ordbek.title.copyWith(fontSize: 16)),
      ),
      bottomNavigationBar: ConfirmBar(
        label: tr('Save'),
        doneLabel: tr('Saved'),
        onPress: save,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('${widget.product['p_name'] ?? ''}',
                style: Ordbek.title.copyWith(fontSize: 18)),
            16.heightBox,
            Text(tr('Price'), style: Ordbek.caption),
            6.heightBox,
            TextField(
              controller: price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(hintText: '0'),
            ),
            16.heightBox,
            Text(tr('How many are left'), style: Ordbek.caption),
            6.heightBox,
            Row(
              children: <Widget>[
                IconButton(
                  onPressed: () {
                    final int now = moneyValue(stock.text);
                    setState(() => stock.text = '${now > 0 ? now - 1 : 0}');
                  },
                  icon: const Icon(Icons.remove_circle_outline, color: inkColor),
                ),
                Expanded(
                  child: TextField(
                    controller: stock,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(
                      () => stock.text = '${moneyValue(stock.text) + 1}'),
                  icon: const Icon(Icons.add_circle_outline, color: inkColor),
                ),
              ],
            ),
            16.heightBox,
            Text(tr('Colours'), style: Ordbek.caption),
            8.heightBox,
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                // The product's own colours come first: a colour that is not in
                // the standard palette still has to show as chosen.
                for (final int colour in <int>{
                  ...colours,
                  ...productColorPalette,
                })
                  GestureDetector(
                    onTap: () => setState(() {
                      if (colours.contains(colour)) {
                        colours.remove(colour);
                      } else {
                        colours.add(colour);
                      }
                    }),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Color(colour),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colours.contains(colour)
                              ? inkColor
                              : const Color(0xFFE7EAEC),
                          width: colours.contains(colour) ? 3 : 1,
                        ),
                      ),
                      child: colours.contains(colour)
                          ? const Icon(Icons.check,
                              size: 20, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            10.heightBox,
            Text('${colours.length} ${tr('selected')}',
                style: Ordbek.caption),
          ],
        ),
      ),
    );
  }
}
