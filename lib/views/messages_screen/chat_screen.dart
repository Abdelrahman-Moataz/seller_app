import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/views/messages_screen/components/chat_bubble.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/widgets/text_style.dart';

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

  Stream<QuerySnapshot> _messages() {
    return fireStore
        .collection(chatsCollection)
        .doc(chatDocId)
        .collection(messagesCollection)
        .orderBy('created_on', descending: false)
        .snapshots();
  }

  Future<void> _send() async {
    final text = msgController.text.trim();
    if (text.isEmpty || chatDocId.isEmpty || sending) return;
    setState(() => sending = true);
    msgController.clear();
    final chat = fireStore.collection(chatsCollection).doc(chatDocId);
    try {
      // Only the fields this side owns. The shopper and vendor ids on the
      // document belong to the shopper who created it.
      await chat.update({
        'created_on': FieldValue.serverTimestamp(),
        'last_msg': text,
      });
      await chat.collection(messagesCollection).doc().set({
        'created_on': FieldValue.serverTimestamp(),
        'msg': text,
        'uid': currentUser!.uid,
      });
    } catch (e) {
      VxToast.show(context, msg: e.toString());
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
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (!snapshot.hasData) return loadingIndicator();
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Center(
                    child: normalText(text: tr("No messages yet"), color: darkGrey),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) => chatBubble(docs[index]),
                );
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
