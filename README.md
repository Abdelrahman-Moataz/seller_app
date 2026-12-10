# Ordbek Seller

The merchant app for Ordbek: one Flutter app on one Firebase project with the
shopper app (`eMart_App`). A vendor signs in, adds products, and moves orders
through placed, confirmed, on delivery and delivered, and marks the cash as
collected.

## Firebase

The app is **not yet registered** as its own Android app in the Firebase
project, so `lib/firebase_options.dart` supplies the project's options in code
and the google-services plugin is applied only when `android/app/google-services.json`
exists. This is temporary:

1. Firebase console > Project settings > Add app > Android, package `com.ordbek.seller`
2. download `google-services.json` into `android/app/`
3. delete `lib/firebase_options.dart` and call `Firebase.initializeApp()` with
   no options in `main.dart`

`google-services.json` is gitignored. The client key in
`lib/firebase_options.dart` is public by design; the database is protected by
the security rules in the shopper repo (`firestore.rules`), not by the key.

## Demo data

The demo shop ("Shop Demo Store") lives in the same database and was seeded the way a
vendor would: a real vendor account (`seller@shopdemo.app`), 21 products owned by
that account, and six orders in different states placed by a demo shopper
account (`buyer@shopdemo.app`). Passwords for both demo accounts are held in the
vault; rotate them before this is used by anyone real.

## Download the app

The Android APK is built from `main` by GitHub Actions on every push and attached to the `apk-latest` release:

https://github.com/Abdelrahman-Moataz/seller_app/releases/download/apk-latest/ordbek-seller.apk

It is signed with the debug key, so it installs on any phone for testing. The app opens in Arabic with an English toggle in the settings screen, and checkout is cash on delivery only.
