import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/controllers/products_controller.dart';
import 'package:emart_seller/widgets/custom_textfield.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';

import '../../widgets/text_style.dart';
import 'componens/product_dropdown.dart';
import 'componens/product_images.dart';

class AddProduct extends StatelessWidget {
  const AddProduct({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var controller = Get.find<ProductsController>();
    return Obx(
      () => Scaffold(
        backgroundColor: surfaceColor,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back,
            ),
          ),
          title: boldText(text: tr("Add product"), size: 16.0, color: inkColor),
          actions: [
            if (controller.isLoading.value) loadingIndicator(circleColor: white),
          ],
        ),
        // The save action lives in one bar at the bottom, and it says what it
        // did before it goes back.
        bottomNavigationBar: ConfirmBar(
          label: tr('Save'),
          doneLabel: tr('Saved'),
          onPress: () async {
            controller.isLoading(true);
            // The upload has to finish before the product is saved, otherwise
            // the saved image list is empty.
            await controller.uploadImages();
            await controller.uploadProducts(context);
            Get.back();
          },
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                customTextField(
                    hint: "BMW",
                    label: tr("Product name"),
                    controller: controller.pNameController),
                10.heightBox,
                customTextField(
                    hint: tr("Nice product"),
                    label: tr("Description"),
                    isDesc: true,
                    controller: controller.pDescController),
                10.heightBox,
                customTextField(
                    hint: "EG 100",
                    label: tr("Price"),
                    controller: controller.pPriceController),
                10.heightBox,
                customTextField(
                    hint: "20",
                    label: tr("Quantity"),
                    controller: controller.pQuantityController),
                10.heightBox,
                productDropDown("Category", controller.categoryList,
                    controller.categoryValue, controller),
                10.heightBox,
                productDropDown("Subcategory", controller.subCategoryList,
                    controller.subCategoryValue, controller),
                10.heightBox,
                const Divider(color: lightGrey),
                boldText(text: tr("Choose product images")),
                10.heightBox,
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(
                      3,
                      (index) => controller.pImgsList[index] != null
                          ? Image.file(
                              controller.pImgsList[index],
                              width: 100,
                            ).onTap(() {
                              controller.pickImage(index, context);
                            })
                          : productImages(label: "${index + 1}").onTap(() {
                              controller.pickImage(index, context);
                            }),
                    ),
                  ),
                ),
                10.heightBox,
                normalText(
                    text: tr("First Image will be your display Image"),
                    color: fontGrey),
                const Divider(color: lightGrey),
                10.heightBox,
                boldText(text: tr("Choose product colors")),
                10.heightBox,
                Obx(
                  () => Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: List.generate(
                        9,
                        (index) => Container(
                              width: 50,
                              height: 50,
                              // The tick lives inside the swatch it marks, and
                              // its colour is chosen against that swatch: a
                              // white tick on a pale swatch cannot be seen.
                              decoration: BoxDecoration(
                                color: Color(productColorPalette[index]),
                                shape: BoxShape.circle,
                              ),
                              child: controller.selectedColorIndex.value == index
                                  ? Icon(
                                      Icons.done,
                                      color: Color(productColorPalette[index])
                                                  .computeLuminance() >
                                              0.5
                                          ? inkColor
                                          : whiteColor,
                                    )
                                  : null,
                            ).onTap(() {
                              controller.selectedColorIndex.value = index;
                            })),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
