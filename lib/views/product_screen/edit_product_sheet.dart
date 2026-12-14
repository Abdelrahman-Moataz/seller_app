import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store.dart';
import 'package:emart_seller/theme/ordbek.dart';

/// Changing what a product costs, how many are left, and which colours it comes
/// in, without deleting it and adding it again.
///
/// The shop could only edit these by recreating the product, which lost its
/// photo and its place in the catalogue.
Future<void> editProductSheet(BuildContext context, Map<String, dynamic> product) async {
  final String id = '${product['_id'] ?? product['id'] ?? ''}';
  if (id.isEmpty) return;

  final TextEditingController price =
      TextEditingController(text: '${product['p_price'] ?? ''}');
  final TextEditingController stock =
      TextEditingController(text: '${product['p_quantity'] ?? ''}');
  final List<int> colours = List<int>.from(productColors(product));
  bool busy = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheet) {
      return StatefulBuilder(
        builder: (BuildContext sheetContext, StateSetter setSheet) {
          Future<void> save() async {
            if (busy) return;
            setSheet(() => busy = true);
            try {
              await Store.updateProduct(id, <String, dynamic>{
                'p_price': price.text.trim(),
                'p_quantity': stock.text.trim(),
                'p_colors': colours,
              });
              if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              VxToast.show(context, msg: tr('Saved'));
            } catch (error) {
              if (sheetContext.mounted) setSheet(() => busy = false);
              VxToast.show(context, msg: friendlyDataError(error));
            }
          }

          return SafeArea(
            child: Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: whiteColor,
                borderRadius: Ordbek.cardRadius,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(tr('Edit product'),
                      style: Ordbek.title.copyWith(fontSize: 16)),
                  12.heightBox,
                  Text(tr('Price'), style: Ordbek.caption),
                  6.heightBox,
                  TextField(
                    controller: price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  14.heightBox,
                  Text(tr('How many are left'), style: Ordbek.caption),
                  6.heightBox,
                  Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () {
                          final int now = moneyValue(stock.text);
                          if (now > 0) stock.text = '${now - 1}';
                          setSheet(() {});
                        },
                        icon: const Icon(Icons.remove_circle_outline,
                            color: inkColor),
                      ),
                      Expanded(
                        child: TextField(
                          controller: stock,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          stock.text = '${moneyValue(stock.text) + 1}';
                          setSheet(() {});
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: inkColor),
                      ),
                    ],
                  ),
                  14.heightBox,
                  Text(tr('Colours'), style: Ordbek.caption),
                  8.heightBox,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final int colour in productColorPalette)
                        GestureDetector(
                          onTap: () {
                            setSheet(() {
                              if (colours.contains(colour)) {
                                colours.remove(colour);
                              } else {
                                colours.add(colour);
                              }
                            });
                          },
                          child: Container(
                            width: 34,
                            height: 34,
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
                                    size: 18, color: Colors.white)
                                : null,
                          ),
                        ),
                    ],
                  ),
                  18.heightBox,
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: busy ? null : save,
                      child: Text(tr('Save')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
