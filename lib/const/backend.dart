import 'package:supabase_flutter/supabase_flutter.dart';

/// The backend the shop talks to.
///
/// The publishable key is the only key this project accepts: the legacy anon
/// key is switched off and every endpoint answers it with "Invalid API key".
/// A publishable key is meant to ship inside an app; row level security decides
/// what a signed-in shop may read or write.
const String supabaseUrl = 'https://vlauhoffzecvrmzqslxc.supabase.co';
const String supabaseKey = 'sb_publishable_olh_oTeuLwWoN_myn0I2cQ_SkenYm4X';

SupabaseClient get supabase => Supabase.instance.client;

/// The signed-in shop, in the shape the screens already use: the same `uid` and
/// `email` the Firebase user carried, so a screen reading `currentUser!.uid`
/// did not have to change.
class AppUser {
  final String uid;
  final String email;

  const AppUser(this.uid, this.email);
}

AppUser? get currentUser {
  try {
    final User? user = supabase.auth.currentUser;
    if (user == null) return null;
    return AppUser(user.id, user.email ?? '');
  } catch (_) {
    return null;
  }
}

AppUser? get signedInUser => currentUser;

String? get currentUserId => currentUser?.uid;

// Tables, under the names the app has always used for its collections.
const vendorsCollection = 'vendors';
const productsCollection = 'products';
const chatsCollection = 'chats';
const messagesCollection = 'messages';
const ordersCollection = 'orders';
const orderItemsCollection = 'order_items';
const reviewsCollection = 'reviews';
