import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:emart_seller/services/write_guard.dart';

/// Where the shop screens get their data.
///
/// Every read returns plain maps with their id in `_id`, the shape the widgets
/// already draw, and every write goes through `guardedWrite`, so a write the
/// policies refuse is thrown instead of quietly changing nothing.
class Store {
  static SupabaseClient get db => Supabase.instance.client;

  static String? get uid {
    try {
      return db.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  static bool get signedIn => uid != null;

  static String get myEmail {
    try {
      return db.auth.currentUser?.email ?? '';
    } catch (_) {
      return '';
    }
  }

  // ------------------------------------------------------------------ rows --
  static Map<String, dynamic>? row(dynamic raw) {
    final Map<String, dynamic>? map = asRow(raw);
    if (map == null) return null;
    map['_id'] = '${map['id'] ?? map['_id'] ?? ''}';
    return map;
  }

  static List<Map<String, dynamic>> rows(dynamic data) {
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
    for (final Map<String, dynamic> raw in asRows(data)) {
      final Map<String, dynamic>? map = row(raw);
      if (map != null) out.add(map);
    }
    return out;
  }

  // ------------------------------------------------------- live reads ------
  static int _channelSeq = 0;

  /// A read that stays current: run [fetch], then run it again whenever one of
  /// the [watch] tables changes. The tables are only a signal - the query is
  /// re-run, so row level security decides what comes back, and a view can be
  /// read live even though views are never broadcast.
  static Stream<List<Map<String, dynamic>>> live({
    required Future<dynamic> Function(SupabaseClient db) fetch,
    required List<String> watch,
  }) {
    late StreamController<List<Map<String, dynamic>>> controller;
    RealtimeChannel? channel;
    StreamSubscription<AuthState>? authSub;
    bool closed = false;

    Future<void> refresh() async {
      try {
        final dynamic data = await fetch(db);
        if (!closed) controller.add(rows(data));
      } catch (error) {
        if (!closed) controller.addError(error);
      }
    }

    // A channel that joins while nobody is signed in stays anonymous for the
    // rest of its life: the client sets its token when the session arrives, but
    // an already-joined channel is never re-authorised, so it receives nothing.
    // Measured on the live project: subscribing before signing in gave zero
    // events, subscribing after gave every one. So the channel is rebuilt when
    // the person signs in or out. A token refresh does not need this - the
    // client re-authorises the existing channel for that.
    void openChannel() {
      final RealtimeChannel ch = db.channel('seller-live-${_channelSeq++}');
      for (final String table in watch) {
        ch.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: (PostgresChangePayload payload) => refresh(),
        );
      }
      ch.subscribe();
      channel = ch;
    }

    /// A channel that joins before the session exists stays anonymous for the
    /// rest of its life: the socket is opened with whatever token the client
    /// holds at that moment, and an already-joined channel is never
    /// re-authorised. A screen built during the restore of a saved session
    /// therefore never heard a single change, which is why an edited product
    /// stayed stale until the screen was opened again. So a channel is only
    /// opened once there is a session, and the auth listener below opens it
    /// when the session arrives.
    void openWhenSignedIn() {
      if (db.auth.currentSession == null) {
        debugPrint('live: waiting for the session before subscribing');
        return;
      }
      openChannel();
    }

    void reopen() {
      final RealtimeChannel? old = channel;
      channel = null;
      if (old != null) db.removeChannel(old);
      try {
        openWhenSignedIn();
      } catch (error) {
        debugPrint('live: no realtime channel ($error)');
      }
      refresh();
    }

    controller = StreamController<List<Map<String, dynamic>>>(
      onListen: () async {
        await refresh();
        if (closed) return;
        // A live channel is an extra, not the read itself: where there is no
        // backend (a widget test) the screen shows the read's own error instead
        // of crashing on the way to a channel it cannot open.
        try {
          openWhenSignedIn();
        } catch (error) {
          debugPrint('live: no realtime channel ($error)');
        }
        try {
          authSub = db.auth.onAuthStateChange.listen((AuthState state) {
            if (closed) return;
            if (state.event == AuthChangeEvent.signedIn ||
                state.event == AuthChangeEvent.signedOut) {
              reopen();
            }
          });
        } catch (error) {
          debugPrint('live: no auth listener ($error)');
        }
      },
      onCancel: () {
        closed = true;
        authSub?.cancel();
        authSub = null;
        final RealtimeChannel? ch = channel;
        channel = null;
        if (ch != null) db.removeChannel(ch);
      },
    );

    return controller.stream;
  }

  static Future<List<Map<String, dynamic>>> once(
          Future<dynamic> Function(SupabaseClient db) fetch) async =>
      rows(await fetch(db));

  // --------------------------------------------------------------- reads ---
  /// This shop's own row, watched so a name or photo change lands at once.
  static Stream<List<Map<String, dynamic>>> myShop() {
    final String? me = uid;
    if (me == null) return Stream<List<Map<String, dynamic>>>.value(const []);
    return live(
      watch: const <String>['vendors'],
      fetch: (db) => db.from('vendors').select().eq('id', me).limit(1),
    );
  }

  static Future<Map<String, dynamic>?> myShopOnce() async {
    final String? me = uid;
    if (me == null) return null;
    final List<Map<String, dynamic>> rows = await once(
      (db) => db.from('vendors').select().eq('id', me).limit(1),
    );
    return rows.isEmpty ? null : rows.first;
  }

  static Stream<List<Map<String, dynamic>>> myProducts() {
    final String? me = uid;
    if (me == null) return Stream<List<Map<String, dynamic>>>.value(const []);
    return live(
      watch: const <String>['products'],
      fetch: (db) => db
          .from('products')
          .select()
          .eq('vendor_id', me)
          .order('created_at', ascending: false),
    );
  }

  /// The orders that contain at least one of this shop's line items. The policy
  /// on orders decides it; the view rebuilds the arrays the screen reads.
  static Stream<List<Map<String, dynamic>>> myOrders() {
    final String? me = uid;
    if (me == null) return Stream<List<Map<String, dynamic>>>.value(const []);
    return live(
      watch: const <String>['orders', 'order_items'],
      fetch: (db) => db
          .from('orders_with_items')
          .select()
          .order('order_date', ascending: false),
    );
  }

  static Stream<List<Map<String, dynamic>>> myReviews() {
    final String? me = uid;
    if (me == null) return Stream<List<Map<String, dynamic>>>.value(const []);
    return live(
      watch: const <String>['reviews'],
      fetch: (db) => db.from('reviews').select().eq('vendor_id', me),
    );
  }

  static Stream<List<Map<String, dynamic>>> productReviews(String productId) =>
      live(
        watch: const <String>['reviews'],
        fetch: (db) => db
            .from('reviews')
            .select()
            .eq('product_id', productId)
            .order('created_on', ascending: false),
      );

  /// This shop's conversations, newest first. Both sides of a conversation are
  /// listened to, because the shopper opens it in `to_id` and the shop's reply
  /// can leave the shop's id in `from_id`.
  static Stream<List<Map<String, dynamic>>> conversations() {
    final String? me = uid;
    if (me == null) return Stream<List<Map<String, dynamic>>>.value(const []);
    return live(
      watch: const <String>['chats'],
      fetch: (db) => db
          .from('chats')
          .select()
          .or('from_id.eq.$me,to_id.eq.$me')
          .order('created_on', ascending: false),
    );
  }

  static Stream<List<Map<String, dynamic>>> messages(String chatId) => live(
        watch: const <String>['messages'],
        fetch: (db) => db
            .from('messages')
            .select()
            .eq('chat_id', chatId)
            // postgrest's order() is descending unless told otherwise, and a
            // conversation reads oldest first. Without this the chat list came
            // out upside down.
            .order('created_on', ascending: true),
      );

  // -------------------------------------------------------------- writes ---
  /// The four fields the policies let a shop move on an order. Anything else is
  /// refused by the trigger on the table, and the refusal reaches the screen.
  static const List<String> orderFields = <String>[
    'order_confirmed',
    'order_on_delivery',
    'order_delivered',
    'payment_status',
    // A return is a real state. 0009_returns.sql added it to the trigger's
    // allowed list, so this switch works instead of being refused.
    'order_returned',
  ];

  static Future<void> setOrderField(String orderId, String field, dynamic value) async {
    if (!orderFields.contains(field)) {
      throw WriteRefused('change $field on an order');
    }
    await guardedWrite(
      () => db
          .from('orders')
          .update(<String, dynamic>{field: value})
          .eq('id', orderId)
          .select(),
      what: 'change $field on the order',
    );
  }

  /// The phone's address for notifications, written against the account that
  /// is signed in. One row per device: signing in again on the same phone
  /// replaces the row rather than adding another.
  static Future<void> saveDeviceToken({
    required String uid,
    required String token,
    String platform = 'android',
  }) async {
    await guardedWrite(
      () => db.from('device_tokens').upsert(<String, dynamic>{
        'token': token,
        'user_id': uid,
        'platform': platform,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).select(),
      what: 'save the notification address',
    );
  }

  /// Signing out takes this phone off the account's notifications.
  static Future<void> removeDeviceToken(String token) async {
    await guardedWrite(
      () => db.from('device_tokens').delete().eq('token', token).select(),
      what: 'remove the notification address',
    );
  }

  // ---------------------------------------------------------- delivery ---
  /// Every governorate and the fee this shop charges to deliver there.
  static Future<List<Map<String, dynamic>>> deliveryZones() => once(
        (db) => db.from('delivery_zones').select().order('fee').order('code'),
      );

  /// Change one governorate's fee (and how many days it takes). The table's
  /// policy only lets a shop write it, so a shopper's attempt changes nothing
  /// and `guardedWrite` throws instead of pretending.
  static Future<void> saveDeliveryZone({
    required String code,
    required num fee,
    required int etaDays,
  }) async {
    if (uid == null) throw WriteRefused('change a delivery price while signed out');
    await guardedWrite(
      () => db
          .from('delivery_zones')
          .update(<String, dynamic>{
            'fee': fee,
            'eta_days': etaDays,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('code', code)
          .select(),
      what: 'change the delivery price',
    );
  }

  static Future<void> saveShop(Map<String, dynamic> fields) async {
    final String? me = uid;
    if (me == null) throw WriteRefused('save the shop while signed out');
    await guardedWrite(
      () => db.from('vendors').upsert(<String, dynamic>{...fields, 'id': me}).select(),
      what: 'save the shop details',
    );
  }

  static Future<String> createProduct(Map<String, dynamic> fields) async {
    final String? me = uid;
    if (me == null) throw WriteRefused('add a product while signed out');
    final List<Map<String, dynamic>> written = await guardedWrite(
      () => db.from('products').insert(<String, dynamic>{
        ...fields,
        'vendor_id': me,
      }).select(),
      what: 'add the product',
    );
    return '${written.first['id']}';
  }

  static Future<void> updateProduct(String productId, Map<String, dynamic> fields) async {
    await guardedWrite(
      () => db.from('products').update(fields).eq('id', productId).select(),
      what: 'save the product',
    );
  }

  static Future<void> deleteProduct(String productId) async {
    await guardedWrite(
      () => db.from('products').delete().eq('id', productId).select(),
      what: 'remove the product',
    );
  }

  static Future<void> sendMessage(String chatId, String message) async {
    final String? me = uid;
    if (me == null) throw WriteRefused('send a message while signed out');
    await guardedWrite(
      () => db.from('messages').insert(<String, dynamic>{
        'chat_id': chatId,
        'uid': me,
        'msg': message,
      }).select(),
      what: 'send the message',
    );
  }

  static Future<void> changePassword(String password) async {
    await db.auth.updateUser(UserAttributes(password: password));
  }
}
