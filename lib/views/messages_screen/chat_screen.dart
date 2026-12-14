import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/store.dart';
import 'package:emart_seller/views/messages_screen/components/chat_bubble.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/widgets/text_style.dart';
import 'package:emart_seller/services/data_errors.dart';

/// One conversation between a shopper and this shop.
///
/// The chat document is the one the shopper app creates: its id is the two
/// user ids sorted and joined, fromId is the shopper and toId is this vendor.
/// Arguments: [chatDocId, shopperName].
class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final String chatDocId;
  late final String friendName;
  final msgController = TextEditingController();
  bool sending = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    chatDocId = (args is List && args.isNotEmpty) ? "${args[0]}" : '';
    friendName = (args is List && args.length > 1) ? "${args[1]}" : 'Shopper';
  }

  @override
  void dispose() {
    msgController.dispose();
    super.dispose();
  }

  /// The conversation, or a stream that reports why it could not be read: a
  /// throw here would leave the screen blank instead of saying what is wrong.
  Stream<List<Map<String, dynamic>>> _messages() {
    try {
      return Store.messages(chatDocId);
    } catch (e) {
      return Stream<List<Map<String, dynamic>>>.error(e);
    }
  }

  Future<void> _send() async {
    final text = msgController.text.trim();
    if (text.isEmpty || chatDocId.isEmpty || sending) return;
    setState(() => sending = true);
    msgController.clear();
    try {
      // The message row is the only write: a trigger moves the conversation's
      // last message and its date, so the list and the chat cannot disagree.
      await Store.sendMessage(chatDocId, text);
    } catch (e) {
      VxToast.show(context, msg: friendlyDataError(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back, color: purpleColor),
        ),
        backgroundColor: white,
        title: boldText(text: friendName, size: 16.0, color: fontGrey),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _messages(),
              builder: (context,
                  AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: normalText(
                          text: tr("The messages could not load"),
                          color: darkGrey),
                    ),
                  );
                }
                if (!snapshot.hasData) return loadingIndicator();
                final docs = snapshot.data!;
                if (docs.isEmpty) {
                  return Center(
                    child: normalText(text: tr("No messages yet"), color: darkGrey),
                  );
                }
                return ChatMessageList(docs: docs, senderName: friendName);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: msgController,
                    textInputAction: TextInputAction.send,
                    onFieldSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: tr("Enter message"),
                      border: OutlineInputBorder(
                          borderSide: BorderSide(color: purpleColor)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: purpleColor)),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: sending ? null : _send,
                  icon: const Icon(Icons.send, color: purpleColor),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

/// The conversation, newest message at the bottom.
///
/// The list is reversed: it opens at the newest message and stays there when a
/// new one arrives or the keyboard opens.
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({Key? key, required this.docs, this.senderName = ''})
      : super(key: key);

  final List<Map<String, dynamic>> docs;

  /// The shopper's name, shown above their messages. The vendor's own
  /// messages are labelled "You".
  final String senderName;

  @override
  Widget build(BuildContext context) {
    final String? myUid = signedInUid();
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(8),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final dynamic data = docs[docs.length - 1 - index];
        final bool mine = data['uid'] == myUid;
        return chatBubble(data,
            isMine: mine, senderName: mine ? tr('You') : senderName);
      },
    );
  }
}

/// The signed-in vendor's id, or null when there is no session to read.
///
/// A signed-out app must not crash the conversation: `currentUser` itself
/// throws when Firebase has not started.
String? signedInUid() {
  try {
    return currentUser?.uid;
  } catch (_) {
    return null;
  }
}
