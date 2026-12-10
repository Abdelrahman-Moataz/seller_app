import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:emart_seller/services/product_helpers.dart';

class ProductDetails extends StatelessWidget {
  final dynamic data;
  const ProductDetails({Key? key, this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: boldText(text: "${data['p_name']}", color: fontGrey, size: 16.0),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            productImageCount(data) == 0
                ? imagePlaceholder(width: double.infinity, height: 350)
                : VxSwiper.builder(
                    autoPlay: true,
                    height: 350,
                    itemCount: productImageCount(data),
                    aspectRatio: 16 / 9,
                    viewportFraction: 1.0,
                    itemBuilder: (context, index) {
                      return productImage(
                        data,
                        index: index,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
            10.heightBox,
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  boldText(
                      text: "${data['p_name']}", color: fontGrey, size: 16.0),
                  10.heightBox,
                  Row(
                    children: [
                      boldText(
                          text: "${data['p_category']}",
                          color: fontGrey,
                          size: 16.0),
                      10.heightBox,
                      normalText(
                          text: "${data['p_subcategory']}",
                          color: fontGrey,
                          size: 16.0)
                    ],
                  ),
                  10.heightBox,

                  /// rating

                  VxRating(
                    isSelectable: false,
                    value: ratingOf(data) ?? 0,
                    onRatingUpdate: (value) {},
                    normalColor: textfieldGrey,
                    selectionColor: golden,
                    count: 5,
                    size: 25,
                    maxRating: 5,
                  ),

                  10.heightBox,
                  boldText(
                      text: "EG ${data['p_price']}", color: red, size: 18.0),

                  20.heightBox,
                  Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 100,
                            child: boldText(text: tr("Color"), color: fontGrey),
                            //child: tr("Color: ").text.color(textfieldGrey).make(),
                          ),
                          Row(
                            children: List.generate(
                                productColors(data).length,
                                (index) => VxBox()
                                        .size(40, 40)
                                        .roundedFull
                                        .color(Color(productColors(data)[index]))
                                        .margin(const EdgeInsets.symmetric(
                                            horizontal: 4))
                                        .make()
                                        .onTap(() {
                                      //controller.changeColorIndex(index);
                                    })),
                          ),
                        ],
                      ),
                      10.heightBox,
                      Row(
                        children: [
                          SizedBox(
                            width: 100,
                            child: boldText(text: tr("Quantity"), color: fontGrey),
                          ),
                          normalText(
                              text: "${data['p_quantity']} items",
                              color: fontGrey),
                        ],
                      ),
                    ],
                  ).box.white.padding(const EdgeInsets.all(8)).make(),
                  const Divider(),
                  20.heightBox,
                  boldText(text: tr("Description"), color: fontGrey),

                  10.heightBox,
                  normalText(text: "${data['p_desc']}", color: fontGrey),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
