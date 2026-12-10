import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/services/store_services.dart';
import 'package:emart_seller/views/product_screen/add_new_product.dart';
import 'package:emart_seller/views/product_screen/product_details.dart';
import 'package:emart_seller/widgets/appbar_widget.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';

import '../../widgets/text_style.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var controller = Get.put(ProductsController());
    return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await controller.getCategories();
            controller.populateCategoryList();
            Get.to(() => const AddProduct());
          },
          backgroundColor: purpleColor,
          child: const Icon(
            Icons.add,
          ),
        ),
        appBar: appBarWidget(products),
        body: StreamBuilder(
          stream: StoreServices.getProducts(currentUser!.uid),
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) {
              return loadingIndicator();
            } else {
              var data = snapshot.data!.docs;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: List.generate(
                      data.length,
                      (index) => ListTile(
                        onTap: () {
                          Get.to(() => ProductDetails(data: data[index]));
                        },
                        leading: productImage(data[index],
                            width: 100, height: 100),
                        title: boldText(
                            text: "${data[index]['p_name']}", color: fontGrey),
                        subtitle: Row(
                          children: [
                            normalText(
                                text: "EG ${data[index]['p_price']}",
                                color: fontGrey),
                            10.widthBox,
                            boldText(
                                text: data[index]['is_featured'] == true
                                    ? "Featured"
                                    : "",
                                color: green),
                          ],
                        ),
                        trailing: VxPopupMenu(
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
                                      color: data[index]['featured_id'] ==
                                                  currentUser!.uid &&
                                              i == 0
                                          ? green
                                          : darkGrey,
                                    ),
                                    10.widthBox,
                                    normalText(
                                        text: data[index]['featured_id'] ==
                                                    currentUser!.uid &&
                                                i == 0
                                            ? "Removed featured"
                                            : popupMenuTitles[i],
                                        color: darkGrey)
                                  ],
                                ).onTap(() {
                                  switch (i) {
                                    case 0:
                                      if (data[index]['is_featured'] == true) {
                                        controller
                                            .removeFeatured(data[index].id);
                                        VxToast.show(context, msg: tr("Removed"));
                                      } else {
                                        controller.addFeatured(data[index].id);
                                        VxToast.show(context, msg: tr("Added"));
                                      }
                                      break;
                                    case 1:
                                      break;
                                    case 2:
                                      controller.removeProduct(data[index].id);
                                      VxToast.show(context,
                                          msg: tr("Product removed"));
                                      break;
                                  }
                                }),
                              ),
                            ),
                          ).box.white.rounded.width(200).make(),
                          clickType: VxClickType.singleClick,
                          child: const Icon(Icons.more_vert_rounded),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          },
        ));
  }
}
