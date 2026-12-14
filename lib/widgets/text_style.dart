import 'package:emart_seller/const/const.dart';

/// Text on this app's surfaces.
///
/// The colour defaults to the theme's ink, never to white: the surfaces are
/// light, so a white default painted every label invisible. A screen that sits
/// on a dark surface (the brand green, a filled card) passes whiteColor
/// explicitly, and test/contrast_test.dart checks every screen for text that
/// cannot be read against what is behind it.
Widget normalText({text, Color? color, size = 14.0}) {
  return "$text".text.color(color ?? inkColor).size(size).make();
}

Widget boldText({text, Color? color, size = 14.0}) {
  return "$text".text.semiBold.color(color ?? inkColor).size(size).make();
}
