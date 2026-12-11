import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:intl/intl.dart' as intl;
import 'package:emart_seller/services/dates.dart';

AppBar appBarWidget(title) {
  return AppBar(
    backgroundColor: white,
    automaticallyImplyLeading: false,
    title: boldText(text: title, color: fontGrey, size: 16.0),
    actions: [
      Center(
        child: boldText(
          text: formatLongDate(DateTime.now()),
          color: purpleColor,
        ),
      ),
      10.heightBox,
    ],
  );
}
