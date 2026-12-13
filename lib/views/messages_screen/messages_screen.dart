import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/dates.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/theme/ordbek.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/widgets/text_style.dart';

import 'chat_screen.dart';

/// Every conversation this shop is part of, newest first.
///
/// The stream is built once and the list reads each chat through the tolerant
/// readers, so a conversation missing a name or a last message still shows up
/// with the shopper, the last thing said and when.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({Key? key}) : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  // Built once: a stream created in build() never settles.
  late final Stream<List<Map<String, dynamic>>> _chats;

  @override
  void initState() {
    super.initState();
    _chats = StoreApi.messages(StoreApi.uid() ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(title: boldText(text: messages, size: 16.0, color: inkColor)),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _chats,
        builder: (BuildContext context,
            AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: tr('The conversations could not load'),
              subtitle: tr('Pull down to try again'),
            );
          }
          if (!snapshot.hasData) return const ListSkeleton(rows: 5);
          final List<Map<String, dynamic>> chats = snapshot.data!;
          if (chats.isEmpty) {
            return EmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: tr('No conversations yet'),
              subtitle: tr('A shopper who writes to the shop lands here.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: chats.length,
            itemBuilder: (BuildContext context, int index) =>
                _row(context, chats[index]),
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, Map<String, dynamic> chat) {
    final String id = docText(chat, '_id');
    // The shopper's name is on the document the shopper wrote; fall back to
    // the sender name, then to a neutral label rather than an empty line.
    final String name = docText(chat, 'friend_name',
        fallback: docText(chat, 'sender_name', fallback: tr('Shopper')));
    final String last = docText(chat, 'last_msg', fallback: tr('No messages yet'));
    final String when = formatTime(docField(chat, 'created_on'));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PressCard(
        onTap: () => Get.to(() => const ChatScreen(), arguments: <String>[id, name]),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: brandSoft,
              child: Icon(Icons.person, color: brandColor),
            ),
            12.widthBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Ordbek.body
                          .copyWith(color: inkColor, fontWeight: FontWeight.w700)),
                  4.heightBox,
                  Text(last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Ordbek.caption),
                ],
              ),
            ),
            8.widthBox,
            Text(when, style: Ordbek.caption),
          ],
        ),
      ),
    );
  }
}
