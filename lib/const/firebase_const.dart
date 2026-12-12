import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

FirebaseAuth auth = FirebaseAuth.instance;
FirebaseFirestore fireStore = FirebaseFirestore.instance;
/// The signed-in user, read live.
///
/// This used to be a top-level `User? currentUser = auth.currentUser`, which
/// froze the value from app start: after signing in, screens still saw null
/// and the dashboard showed "Sign in first" until the app was restarted.
User? get currentUser => signedInUser;

/// The signed-in user, or null when there is no Firebase app at all.
User? get signedInUser {
  try {
    return auth.currentUser;
  } catch (_) {
    return null;
  }
}

//collections
const vendorsCollection = "vendors";
const productsCollection = "products";
const chatsCollection = 'chats';
const messagesCollection = 'messages';
const ordersCollection = "orders";
const reviewsCollection = "reviews";
