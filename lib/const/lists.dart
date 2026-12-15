import 'package:emart_seller/const/const.dart';

final popupMenuTitles = [featured, edit, remove];

/// Colours a product can be listed in. Fixed, so the swatches no longer change
/// on every rebuild.
const productColorPalette = <int>[
  0xFFF44336, // red
  0xFF795548, // brown
  0xFF212121, // black
  0xFF2196F3, // blue
  0xFF4CAF50, // green
  0xFFFF9800, // orange
  0xFF9C27B0, // purple
  0xFFE91E63, // pink
  0xFF009688, // teal
];
const popupMenuIcons = [Icons.featured_play_list, Icons.edit, Icons.delete];

final profileButtonTitles = [
  shopSettings,
  'Delivery prices',
  messages,
  'Language',
  'Appearance',
  'Notifications',
];
const profileButtonIcons = [
  Icons.settings,
  Icons.local_shipping_outlined,
  Icons.chat,
  Icons.language,
  Icons.brightness_6_outlined,
  Icons.notifications_none_rounded,
];
