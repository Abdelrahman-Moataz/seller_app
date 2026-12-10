import 'dart:convert';
import 'package:flutter/material.dart';

/// Helpers for values that a product document may or may not carry.
///
/// Older products were saved without images, without colours, and with a
/// 'p_wishList' key instead of 'p_wishlist'. Reading through these helpers
/// keeps a missing field from throwing on a screen.

String? productImageUrl(dynamic data, {int index = 0}) {
  if (data == null) return null;
  final dynamic raw = data['p_imgs'];
  if (raw is! List || raw.isEmpty || index >= raw.length) return null;
  final dynamic url = raw[index];
  if (url is! String || url.trim().isEmpty) return null;
  return url;
}

int productImageCount(dynamic data) {
  if (data == null) return 0;
  final dynamic raw = data['p_imgs'];
  return raw is List ? raw.length : 0;
}

Widget imagePlaceholder({double? width, double? height}) {
  return Container(
    width: width,
    height: height,
    color: const Color(0xFFEDEDED),
    alignment: Alignment.center,
    child: const Icon(Icons.image_outlined, color: Color(0xFF9E9E9E), size: 32),
  );
}

Widget productImage(
  dynamic data, {
  int index = 0,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  final String? url = productImageUrl(data, index: index);
  if (url == null) return imagePlaceholder(width: width, height: height);
  // Product photos can be a normal URL (seeded demo products) or a base64
  // data URI written straight into the document by the seller app.
  if (url.startsWith('data:image')) {
    try {
      final raw = url.contains(',') ? url.split(',').last : url;
      return Image.memory(
        base64Decode(raw),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) =>
            imagePlaceholder(width: width, height: height),
      );
    } catch (_) {
      return imagePlaceholder(width: width, height: height);
    }
  }
  return Image.network(
    url,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stack) =>
        imagePlaceholder(width: width, height: height),
  );
}

/// Wishlist size, accepting both spellings used by the two apps.
int wishCountOf(dynamic data) {
  if (data == null) return 0;
  final dynamic raw = data['p_wishlist'] ?? data['p_wishList'];
  return raw is List ? raw.length : 0;
}

double? ratingOf(dynamic data) {
  if (data == null) return null;
  return double.tryParse("${data['p_rating']}");
}

/// Colours stored on a product, always as a list of ints.
List<int> productColors(dynamic data) {
  if (data == null) return const [];
  final dynamic raw = data['p_colors'];
  if (raw is! List) return const [];
  return raw.whereType<int>().toList();
}

/// Renders a profile photo that may be a normal URL or a base64 data URI
/// written by the app itself.
Widget avatarImage(String? url,
    {double? width, double? height, BoxFit fit = BoxFit.cover, Widget? fallback}) {
  if (url == null || url.isEmpty) {
    return fallback ?? imagePlaceholder(width: width, height: height);
  }
  if (url.startsWith('data:image')) {
    try {
      final raw = url.contains(',') ? url.split(',').last : url;
      return Image.memory(base64Decode(raw),
          width: width, height: height, fit: fit);
    } catch (_) {
      return fallback ?? imagePlaceholder(width: width, height: height);
    }
  }
  return Image.network(url,
      width: width, height: height, fit: fit,
      errorBuilder: (c, e, s) =>
          fallback ?? imagePlaceholder(width: width, height: height));
}
