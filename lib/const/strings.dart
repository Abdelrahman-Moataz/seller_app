import 'package:emart_seller/l10n/tr.dart';

const appName = "Ordbek Seller";
String get login => tr("Login");
String get welcome => tr("Hi, Welcome to");
String get email => tr("Email");
String get password => tr("Password");
String get forgotPassword => tr("Forgot Password");
String get anyProblem => tr("In case of any difficulty, contact administration");
const emailHint = "eg. vender@mart.com";
const passwordHint = " * * * * * * ";
String get confirmPassword => tr("Confirm Password");
String get termsAndCon => tr("Terms and Conditions");
String get privacyPolicy => tr("PrivacyPolicy");
String get dashBoard => tr("DashBoard");
String get orders => tr("Orders");
String get products => tr("Products");
String get settings => tr("Settings");
String get logInTo => tr("Login to your account");
String get rating => tr("Rating");
String get totalSales => tr("Total Sales");
String get unpaid => tr("Unpaid");
String get popular => tr("Popular Products");
String get featured => tr("Features");
String get edit => tr("Edit");
String get editProfile => tr("Edit Profile");
String get remove => tr("Remove");
String get logout => tr("Logout");
String get shopSettings => tr("Shop Settings");
String get messages => tr("Messages");
String get changeImage => tr("Change Image");
String get save => tr("Save");
String get name => tr("User Name");
String get chats => tr("Chats");
String get orderDetails => tr("Order Ditails");
/// The version the build was made from, passed by the build itself
/// (--dart-define=APP_VERSION=...), never typed in by hand.
/// Which build this is. Empty for the shop's normal build; the preview build
/// passes `--dart-define=APP_CHANNEL=supabase-preview`, and the splash says so.
const String appChannel =
    String.fromEnvironment('APP_CHANNEL', defaultValue: '');
bool get isPreviewBuild => appChannel.isNotEmpty;

const String appVersion =
    String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
const credit = "@Abdelrahman Moataz";

// shop settings strings
const nameHint = "eg. vendor Name";
const shopDescHint = "Enter your shop description";
const shopWebSiteHint = "eg. vendor.ordbek.app";
const shopMobileHint = "eg. +92123456879";
const shopAddressHint = "eg. near Railway Bazaar";
String get description => tr("Description");
String get mobile => tr("shop mobile");
String get webSite => tr("Shop WebSite");
String get shopName => tr("Shop Name");
String get address => tr("Shop Address");
