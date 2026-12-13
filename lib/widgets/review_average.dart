import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store_services.dart';

/// The stars on a product, from what shoppers actually rated.
///
/// Falls back to the old single-field rating only when the product has no
/// reviews at all, and shows the count of reviews beside the stars when there
/// are some.
class ReviewAverage extends StatelessWidget {
  final String productId;
  final double? fallback;

  const ReviewAverage({Key? key, required this.productId, this.fallback})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (productId.isEmpty) return _stars(fallback ?? 0, null);
    // A refused read, or an app that cannot reach Firebase at all, shows the
    // rating the product already carries instead of breaking the whole screen.
    final Stream<QuerySnapshot<Map<String, dynamic>>> reviews;
    try {
      reviews = StoreServices.getProductReviews(productId);
    } catch (_) {
      return _stars(fallback ?? 0, null);
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: reviews,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];
        final double? average = averageOfReviews(docs.map((doc) => doc.data()));
        return _stars(average ?? fallback ?? 0, average == null ? null : docs.length);
      },
    );
  }

  Widget _stars(double value, int? count) {
    return Row(
      children: [
        VxRating(
          isSelectable: false,
          value: value,
          onRatingUpdate: (value) {},
          normalColor: textfieldGrey,
          selectionColor: golden,
          count: 5,
          size: 25,
          maxRating: 5,
        ),
        if (count != null) ...[
          6.widthBox,
          '$count'.text.color(fontGrey).size(12).make(),
        ],
      ],
    );
  }
}
