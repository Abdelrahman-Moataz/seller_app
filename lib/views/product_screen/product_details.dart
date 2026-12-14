import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/review_average.dart';
import 'package:emart_seller/views/product_screen/edit_product_screen.dart';

/// One product as the vendor sees it: what it is, what it costs, how many are
/// left, and what shoppers wrote. The photo grows in from the shelf.
class ProductDetails extends StatelessWidget {
  final dynamic data;
  const ProductDetails({Key? key, this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> product = docData(data) ?? <String, dynamic>{};
    final String id = '${product['_id'] ?? product['id'] ?? ''}';
    final int stock = moneyValue(product['p_quantity']);
    final bool inStock = stock > 0;
    final String description = '${product['p_desc'] ?? ''}'.trim();
    final List<int> colors = productColors(data);
    final String category = '${product['p_category'] ?? ''}';
    final String subCategory = '${product['p_subcategory'] ?? ''}';

    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_rounded, color: inkColor),
        ),
        title: Text(
          '${product['p_name'] ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Ordbek.title.copyWith(fontSize: 17),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: tr('Edit product'),
            onPressed: () => Get.to(() => EditProductScreen(product: product)),
            icon: const Icon(Icons.edit_outlined, color: inkColor),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
        physics: const BouncingScrollPhysics(),
        children: [
          ClipRRect(
            borderRadius: Ordbek.cardRadius,
            child: SizedBox(
              height: 330,
              child: Hero(
                tag: 'product-$id',
                child: productImageCount(data) == 0
                    ? imagePlaceholder(
                        width: double.infinity, height: double.infinity)
                    : VxSwiper.builder(
                        autoPlay: true,
                        height: 330,
                        viewportFraction: 1.0,
                        itemCount: productImageCount(data),
                        itemBuilder: (context, index) => productImage(
                          data,
                          index: index,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
          ),
          14.heightBox,
          Text(
            '${product['p_name'] ?? ''}',
            style: Ordbek.title.copyWith(fontSize: 20),
          ),
          8.heightBox,
          Row(
            children: [
              if (category.isNotEmpty)
                _chip(tr(category), brandSoft, brandColor),
              if (subCategory.isNotEmpty) ...[
                8.widthBox,
                _chip(tr(subCategory), whiteColor, fontGrey),
              ],
            ],
          ),
          12.heightBox,
          Row(
            children: [
              Flexible(
                child: Text(
                  productMoney(product),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Ordbek.price.copyWith(fontSize: 22),
                ),
              ),
              10.widthBox,
              _stockPill(inStock, stock),
            ],
          ),
          10.heightBox,
          ReviewAverage(
            productId: id,
            fallback: ratingOf(data),
          ),
          16.heightBox,
          if (colors.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _cardBox(),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(tr('Color'), style: Ordbek.caption),
                  ),
                  Row(
                    children: List.generate(
                      colors.length,
                      (index) => VxBox()
                          .size(36, 36)
                          .roundedFull
                          .color(Color(colors[index]))
                          .margin(const EdgeInsets.symmetric(horizontal: 4))
                          .make(),
                    ),
                  ),
                ],
              ),
            ),
          if (colors.isNotEmpty) 12.heightBox,
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _cardBox(),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(tr('Quantity'), style: Ordbek.caption),
                ),
                Text(
                  inStock ? '$stock' : tr('Out of stock'),
                  style: Ordbek.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: inStock ? inkColor : red,
                  ),
                ),
              ],
            ),
          ),

          /// the description, only when the product has one
          if (description.isNotEmpty) ...[
            20.heightBox,
            Text(tr('Description'),
                style: Ordbek.title.copyWith(fontSize: 17)),
            8.heightBox,
            Text(description, style: Ordbek.body),
          ],
        ],
      ),
    );
  }

  BoxDecoration _cardBox() => BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7EAEC)),
      );

  Widget _chip(String label, Color background, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: Ordbek.pillRadius,
        border: background == whiteColor
            ? Border.all(color: const Color(0xFFE7EAEC))
            : null,
      ),
      child: Text(
        label,
        style: Ordbek.caption.copyWith(
            color: textColor, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _stockPill(bool inStock, int stock) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: inStock ? const Color(0x1A0E7C66) : const Color(0x1AE53935),
        borderRadius: Ordbek.pillRadius,
      ),
      child: Text(
        !inStock
            ? tr('Out of stock')
            : (stock <= 5 ? '${tr('Only')} $stock ${tr('left')}' : '${tr('In stock')}: $stock'),
        style: Ordbek.caption.copyWith(
          color: inStock ? brandColor : red,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
