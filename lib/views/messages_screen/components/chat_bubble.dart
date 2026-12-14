import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/dates.dart';
import 'package:emart_seller/theme/ordbek.dart';

/// One message in a conversation.
///
/// The two sides are told apart by colour as well as by side: the vendor's own
/// replies are teal with white text, the shopper's are light grey with dark
/// text. Each message says who wrote it above the text, because two bubbles in
/// the same colour told nobody anything.
Widget chatBubble(dynamic data, {bool isMine = false, String senderName = ''}) {
  final bool mine = isMine;
  final String time = formatTime(data['created_on']);
  final Color background = mine ? brandColor : lightGrey;
  final Color text = mine ? whiteColor : inkColor;
  final Color meta = mine ? whiteColor.withOpacity(0.7) : fontGrey;

  return Align(
    // End and start, not left and right: in Arabic the whole row mirrors, and
    // this vendor's own replies swap sides with it.
    alignment:
        mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      margin: const EdgeInsets.only(bottom: 8),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: background,
        borderRadius: mine
            ? const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              )
            : const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (senderName.trim().isNotEmpty)
            Text(
              senderName,
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: meta,
              ),
            ),
          3.heightBox,
          Text(
            "${data['msg']}",
            style: TextStyle(fontSize: 15, height: 1.35, color: text),
          ),
          4.heightBox,
          Text(time, style: TextStyle(fontSize: 10, height: 1.2, color: meta)),
        ],
      ),
    ),
  );
}
