import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:intl/intl.dart' as intl;

/// One message in a conversation. Aligned right when this device sent it.
Widget chatBubble(dynamic data, {bool isMine = false}) {
  final bool mine = isMine;
  final dynamic createdOn = data['created_on'];
  final String time = createdOn == null
      ? ""
      : intl.DateFormat("h:mma").format(createdOn.toDate());

  return Align(
    // End and start, not left and right: in Arabic the whole row mirrors, and
    // this vendor's own replies swap sides with it.
    alignment:
        mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
    child: Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: mine ? purpleColor : lightGrey,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          normalText(
              text: "${data['msg']}", color: mine ? white : fontGrey),
          4.heightBox,
          normalText(text: time, color: mine ? white : darkGrey, size: 11.0),
        ],
      ),
    ),
  );
}
