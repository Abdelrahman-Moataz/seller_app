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
vendor would: a real vendor account (`seller@shopdemo.app`), 35 products across
seven sections owned by that account, and orders in different states placed by a
demo shopper account (`buyer@shopdemo.app`).

Passwords are never written in this repository. The demo shopper's password lives
in the vault entry "Shop Demo buyer (buyer@shopdemo.app)" and the vendor's in
"Shop Demo seller (seller@shopdemo.app)"; ask the vault for them, do not paste
them into notes. Rotate both before this is used by anyone real.

Automated checks sign in as `qa.shopper@shopdemo.app`, a separate QA shopper
account that owns two orders of its own, so the demo accounts' passwords are
never needed by a script.

## Download the app

The Android APK is built from `main` by GitHub Actions on every push and attached to the `apk-latest` release:

https://github.com/Abdelrahman-Moataz/seller_app/releases/download/apk-latest/ordbek-seller.apk

It is signed with the release key held in the `ORDBEK_KEYSTORE_B64` repository secret, so every build carries the same certificate and installs over the previous one. Without that secret the workflow still builds, but on a debug key made fresh on the build machine, and that APK will not install over an older one. The app opens in Arabic with an English toggle in the settings screen, and checkout is cash on delivery only.
