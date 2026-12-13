import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/theme/ordbek.dart';

/// A label and its value, twice, side by side.
///
/// Both columns share the row: the old fixed 130px column overflowed on values
/// like "Cash on Delivery" and on Arabic labels.
Widget orderPlaceDetails({title1, title2, d1, d2}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title1', style: Ordbek.caption),
              4.heightBox,
              Text('$d1',
                  style: Ordbek.body
                      .copyWith(color: inkColor, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title2', style: Ordbek.caption),
              4.heightBox,
              Text('$d2', style: Ordbek.body),
            ],
          ),
        ),
      ],
    ),
  );
}
