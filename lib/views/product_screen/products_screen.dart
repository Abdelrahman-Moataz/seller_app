import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/views/product_screen/add_new_product.dart';
import 'package:emart_seller/views/product_screen/edit_product_screen.dart';
import 'package:emart_seller/views/product_screen/product_details.dart';
import 'package:emart_seller/widgets/appbar_widget.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';

/// The vendor's shelf: every product they sell, newest answers first.
///
/// The list keeps the shape of what is coming while the shop answers, dips
/// under the finger, and opens a product the same way the buyer app does: the
/// photo grows into the detail screen.
class ProductScreen extends StatefulWidget {
  const ProductScreen({Key? key}) : super(key: key);

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductsController controller = Get.put(ProductsController());

  // Built once: a stream created in build() is resubscribed every frame, so
  // the shelf never settles and reads as an empty tab.
  late final Stream<List<Map<String, dynamic>>> _products;

  @override
  void initState() {
    super.initState();
    _products = StoreApi.products(StoreApi.uid() ?? '');
  }

  Future<void> _addProduct() async {
    await controller.getCategories();
    controller.populateCategoryList();
    Get.to(() => const AddProduct());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      floatingActionButton: FloatingActionButton(
        onPressed: _addProduct,
        child: const Icon(Icons.add_rounded),
      ),
      appBar: appBarWidget(products),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _products,
        builder: (BuildContext context,
            AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: friendlyDataError(snapshot.error!),
              subtitle: tr('Pull down to try again'),
            );
          }
          if (!snapshot.hasData) return const ListSkeleton();
          final List<Map<String, dynamic>> data = snapshot.data!;
          if (data.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: tr('No products yet'),
              subtitle: tr('Add your first product and it lands here.'),
              actionLabel: tr('Add a product'),
              onAction: _addProduct,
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
                key: const ValueKey<String>('products'),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: data.length,
                itemBuilder: (context, index) =>
                    _row(context, data[index]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, Map<String, dynamic> p) {
    final String id = '${p['_id'] ?? ''}';
    final String name = '${p['p_name'] ?? ''}';
    final bool featured = p['is_featured'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PressCard(
        onTap: () => Get.to(() => ProductDetails(data: p)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Hero(
                tag: 'product-$id',
                child: productImage(p, width: 64, height: 64),
              ),
            ),
            12.widthBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Ordbek.body.copyWith(
                        color: inkColor, fontWeight: FontWeight.w500),
                  ),
                  4.heightBox,
                  Row(
                    children: [
                      Text(productMoney(p), style: Ordbek.price),
                      if (moneyValue(p['p_quantity']) > 0 &&
                          moneyValue(p['p_quantity']) <= 5) ...[
                        8.widthBox,
                        Text(
                          '${tr('Only')} ${moneyValue(p['p_quantity'])} ${tr('left')}',
                          style: Ordbek.caption.copyWith(
                              color: red, fontWeight: FontWeight.w600),
                        ),
                      ],
                      if (featured) ...[
                        8.widthBox,
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: Ordbek.pillRadius,
                          ),
                          child: Text(
                            tr('Featured'),
                            style: Ordbek.caption.copyWith(
                              color: inkColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            VxPopupMenu(
              arrowSize: 0.0,
              menuBuilder: () => Column(
                children: List.generate(
                  popupMenuTitles.length,
                  (i) => Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(
                          popupMenuIcons[i],
                          color: p['featured_id'] == (StoreApi.uid() ?? '') && i == 0
                              ? brandColor
                              : fontGrey,
                        ),
                        10.widthBox,
                        Text(
                          p['featured_id'] == (StoreApi.uid() ?? '') && i == 0
                              ? tr('Removed featured')
                              : tr(popupMenuTitles[i]),
                          style: Ordbek.caption,
                        ),
                      ],
                    ).onTap(() {
                      switch (i) {
                        case 0:
                          if (featured) {
                            controller.removeFeatured(id);
                            VxToast.show(context, msg: tr('Removed'));
                          } else {
                            controller.addFeatured(id);
                            VxToast.show(context, msg: tr('Added'));
                          }
                          break;
                        case 1:
                          // Edit used to be an empty case: the menu item was
                          // there and tapping it did nothing.
                          Get.to(() => EditProductScreen(
                              product: Map<String, dynamic>.from(p)));
                          break;
                        case 2:
                          controller.removeProduct(id);
                          VxToast.show(context, msg: tr('Product removed'));
                          break;
                      }
                    }),
                  ),
                ),
              ).box.white.rounded.width(200).make(),
              clickType: VxClickType.singleClick,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.more_vert_rounded, color: fontGrey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
