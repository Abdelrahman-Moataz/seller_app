// The round trip between the two apps, run headlessly against the live project.
//
// It signs up a throwaway shopper and a throwaway shop, has the shop publish a
// product with a real photo upload, has the shopper order it, has the shop move
// the order forward, and holds a live subscription to prove the shopper sees
// that change without asking for it. Then a conversation both ways.
//
//   dart run tool/roundtrip.dart
//
// Everything it writes belongs to the two throwaway accounts it makes.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:supabase/supabase.dart';

const String url = 'https://vlauhoffzecvrmzqslxc.supabase.co';
const String key = 'sb_publishable_olh_oTeuLwWoN_myn0I2cQ_SkenYm4X';

int passed = 0;
int failed = 0;

void check(String what, bool ok, [Object? detail]) {
  if (ok) {
    passed++;
    print('  ok   $what');
  } else {
    failed++;
    print('  FAIL $what${detail == null ? '' : ' -> $detail'}');
  }
}

/// A small JPEG, so the upload is a real image and not a text blob.
List<int> _jpeg() {
  final img.Image canvas = img.Image(240, 180);
  for (int y = 0; y < canvas.height; y++) {
    for (int x = 0; x < canvas.width; x++) {
      canvas.setPixelRgba(x, y, (x * 255) ~/ canvas.width, 90, (y * 255) ~/ canvas.height);
    }
  }
  return img.encodeJpg(canvas, quality: 70);
}

/// A session store of its own per client.
///
/// Without this, two clients in one process share the same stored session: the
/// second sign-up overwrites the first, and the "shop" then uploads with the
/// shopper's token, which the storage policy rightly refuses. The apps have one
/// client each, so this only matters here.
class _MemStorage implements GotrueAsyncStorage {
  final Map<String, String> _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _items[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _items.remove(key);
  }
}

SupabaseClient _client() =>
    SupabaseClient(url, key, gotrueAsyncStorage: _MemStorage());

Future<SupabaseClient> _signUp(String stamp, String role) async {
  final SupabaseClient client = _client();
  final String email = 'ordbek.round.$role$stamp@gmail.com';
  final AuthResponse res =
      await client.auth.signUp(email: email, password: 'Round-Trip-9x!');
  if (res.session == null) throw StateError('$role: sign up gave no session');
  print('  $role: $email (${client.auth.currentUser!.id})');
  return client;
}

Future<void> main() async {
  final String stamp = DateTime.now().millisecondsSinceEpoch.toString();

  // The seller app writes the palette's ARGB int (0xFFF44336 = 4294198070). On
  // the live project order_items.color is still a 4-byte integer, which cannot
  // hold it: 0010_colour_width.sql widens it. Set RT_COLOUR to a small number
  // to prove the rest of the flow before that migration is applied.
  final int colour =
      int.tryParse(Platform.environment['RT_COLOUR'] ?? '') ?? 0xFFF44336;

  print('\n== the shop ==');
  final SupabaseClient shop = await _signUp(stamp, 'shop');
  final String shopId = shop.auth.currentUser!.id;

  await shop.from('vendors').upsert(<String, dynamic>{
    'id': shopId,
    'vendor_name': 'Round Trip Shop',
    'email': shop.auth.currentUser!.email,
    'image_url': '',
  }).select();
  final List<dynamic> shopRow =
      await shop.from('vendors').select().eq('id', shopId);
  check('the shop row reads back', shopRow.length == 1);

  // Every storage call happens here, before any second client exists:
  // storage_client 1.5 in a plain Dart process shares header state between
  // clients, so a client made later leaves an earlier one's uploads without its
  // token. Each app has exactly one client, so only this test has to care.
  print('\n== a real photo goes into the shop\'s own folder ==');
  final List<int> jpeg = _jpeg();
  final String photoPath = 'products/$shopId/$stamp.jpg';
  await shop.storage.from('product-images').uploadBinary(
        photoPath,
        Uint8List.fromList(jpeg),
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
      );
  final String photoUrl =
      shop.storage.from('product-images').getPublicUrl(photoPath);
  check('the upload landed under products/<shop id>/',
      photoUrl.contains('/product-images/products/$shopId/'), photoUrl);

  final HttpClient http = HttpClient();
  final HttpClientResponse res =
      await (await http.getUrl(Uri.parse(photoUrl))).close();
  final List<int> fetched = <int>[];
  await for (final List<int> chunk in res) {
    fetched.addAll(chunk);
  }
  check('the public URL serves the bytes back',
      res.statusCode == 200 && fetched.length == jpeg.length, res.statusCode);

  print('\n== the same shop cannot write into someone else\'s folder ==');
  try {
    await shop.storage.from('product-images').uploadBinary(
          'products/00000000-0000-4000-8000-000000000000/stolen.jpg',
          Uint8List.fromList(jpeg),
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
        );
    check('a folder that is not this shop\'s is refused', false,
        'the upload was allowed');
  } catch (e) {
    check('a folder that is not this shop\'s is refused', true, e);
  }

  print('\n== the product, with the photo URL on the row ==');
  final List<Map<String, dynamic>> product = await shop
      .from('products')
      .insert(<String, dynamic>{
        'vendor_id': shopId,
        'p_name': 'Round trip product',
        'p_desc': 'made by the round trip test',
        'p_price': '125',
        'p_quantity': '5',
        'p_category': 'Electronics',
        'p_subcategory': 'Phone accessories',
        'p_seller': 'Round Trip Shop',
        'p_rating': '',
        'p_imgs': <String>[photoUrl],
        'p_colors': <int>[colour],
        'p_wishlist': <String>[],
        'is_featured': false,
        'featured_id': '',
      })
      .select();
  final String productId = '${product.first['id']}';
  check('the product row keeps the photo URL',
      '${product.first['p_imgs']}'.contains(photoUrl));

  print('\n== the shopper ==');
  final SupabaseClient shopper = await _signUp(stamp, 'shopper');
  final String shopperId = shopper.auth.currentUser!.id;
  // The buyer app writes the shopper's profile at sign up, and an order needs
  // it: orders.order_by points at profiles.
  await shopper.from('profiles').upsert(<String, dynamic>{
    'id': shopperId,
    'name': 'Round Trip Shopper',
    'email': shopper.auth.currentUser!.email,
    'image_url': '',
    'cart_count': '00',
    'wishlist_count': '00',
    'order_count': '00',
  }).select();
  final List<dynamic> catalogue =
      await shopper.from('products').select().eq('id', productId);
  check('the shopper sees the product in the catalogue', catalogue.length == 1);

  print('\n== the shopper orders it (colour $colour) ==');
  final String orderId = await shopper.rpc('place_order', params: <String, dynamic>{
    'p_order': <String, dynamic>{
      'order_code': 'RT-$stamp',
      'order_date': DateTime.now().toUtc().toIso8601String(),
      'order_by_name': 'Round Trip Shopper',
      'order_by_email': shopper.auth.currentUser!.email,
      'order_by_address': '1 Test Street',
      'order_by_state': 'Cairo',
      'order_by_city': 'Cairo',
      'order_by_phone': '01000000000',
      'order_by_postalcode': '11511',
      'shipping_method': 'Home Delivery',
      'payment_method': 'Cash on Delivery',
      'total_amount': '125',
    },
    'p_items': <Map<String, dynamic>>[
      <String, dynamic>{
        'vendor_id': shopId,
        'title': 'Round trip product',
        'img': photoUrl,
        'color': colour,
        'qty': 1,
        'tPrice': '125',
      },
    ],
  }).then<String>((dynamic v) => '$v');
  check('place_order returned an order id', orderId.isNotEmpty, orderId);

  final List<dynamic> shopOrders =
      await shop.from('orders_with_items').select().eq('id', orderId);
  check('the shop sees the order', shopOrders.length == 1, shopOrders.length);

  print('\n== the shopper holds a live subscription, then the shop confirms ==');
  final SupabaseClient watcher = _client();
  await watcher.auth.signInWithPassword(
      email: shopper.auth.currentUser!.email!, password: 'Round-Trip-9x!');

  final Completer<Map<String, dynamic>> arrived =
      Completer<Map<String, dynamic>>();
  final RealtimeChannel channel = watcher
      .channel('roundtrip-orders')
      .on(
        RealtimeListenTypes.postgresChanges,
        ChannelFilter(event: 'UPDATE', schema: 'public', table: 'orders'),
        (dynamic payload, [dynamic ref]) {
          final dynamic row = (payload as Map)['new'];
          if (row is Map && '${row['id']}' == orderId && !arrived.isCompleted) {
            arrived.complete(Map<String, dynamic>.from(row));
          }
        },
      );
  channel.subscribe();
  // The realtime socket needs a moment to join before the write it must hear.
  await Future<void>.delayed(const Duration(seconds: 4));

  final List<dynamic> moved = await shop
      .from('orders')
      .update(<String, dynamic>{'order_confirmed': true})
      .eq('id', orderId)
      .select();
  check('the shop moved the order through the guard', moved.length == 1);

  Map<String, dynamic>? pushed;
  try {
    pushed = await arrived.future.timeout(const Duration(seconds: 20));
  } on TimeoutException {
    pushed = null;
  }
  check('the shopper was pushed the change without asking for it',
      pushed != null && pushed['order_confirmed'] == true, pushed);
  await watcher.removeChannel(channel);

  print('\n== a return is the shop\'s to declare ==');
  final List<dynamic> returned = await shop
      .from('orders')
      .update(<String, dynamic>{'order_returned': true})
      .eq('id', orderId)
      .select();
  check('the shop may mark it returned', returned.length == 1);
  final List<dynamic> shopperReturn = await shopper
      .from('orders')
      .update(<String, dynamic>{'order_returned': false})
      .eq('id', orderId)
      .select();
  check('the shopper may not undo the return', shopperReturn.isEmpty,
      shopperReturn.length);

  print('\n== a conversation both ways ==');
  final String chatId = await shopper
      .rpc('open_chat', params: <String, dynamic>{
        'p_friend': shopId,
        'p_friend_name': 'Round Trip Shop',
        'p_sender_name': 'Round Trip Shopper',
      })
      .then<String>((dynamic v) => '$v');
  check('the shopper opened the conversation', chatId.isNotEmpty, chatId);

  await shopper.from('messages').insert(<String, dynamic>{
    'chat_id': chatId,
    'uid': shopperId,
    'msg': 'Is the round trip product in stock?',
  }).select();
  final List<dynamic> seenByShop =
      await shop.from('messages').select().eq('chat_id', chatId);
  check('the shop reads the shopper\'s message', seenByShop.length == 1);

  // A beat between the two messages, so their timestamps differ and "last"
  // means what it says.
  await Future<void>.delayed(const Duration(milliseconds: 1200));
  await shop.from('messages').insert(<String, dynamic>{
    'chat_id': chatId,
    'uid': shopId,
    'msg': 'Yes, five in stock.',
  }).select();
  final List<dynamic> seenByShopper = await shopper
      .from('messages')
      .select()
      .eq('chat_id', chatId)
      .order('created_on', ascending: true);
  check('the shopper reads both messages', seenByShopper.length == 2,
      seenByShopper.length);
  check(
      'the shop\'s reply is the one that came last',
      '${seenByShopper.last['msg']}' == 'Yes, five in stock.',
      seenByShopper
          .map((dynamic m) => '${m['created_on']} ${m['msg']}')
          .join(' | '));
  final List<dynamic> chatRow =
      await shopper.from('chats').select().eq('id', chatId);
  check('the conversation preview follows the reply',
      '${chatRow.first['last_msg']}' == 'Yes, five in stock.');

  print('\n$passed passed, $failed failed');
  for (final SupabaseClient c in <SupabaseClient>[shop, shopper, watcher]) {
    try {
      await c.auth.signOut();
    } catch (_) {
      // A session that was already replaced has nothing to sign out.
    }
  }
  // A realtime socket keeps the VM alive; the run is over when the checks are.
  exit(failed == 0 ? 0 : 1);
}
