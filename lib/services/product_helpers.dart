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
    // A grey glyph on a grey box measured 2.3:1: it has to be visible.
    child: const Icon(Icons.image_outlined, color: Color(0xFF6B7377), size: 32),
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

/// A rating as a whole number from whatever was stored, or 0 when it is not a
/// rating at all.
int ratingValue(dynamic raw) {
  if (raw is int) return raw;
  if (raw is double) return raw.round();
  if (raw is String) {
    final String text = raw.trim();
    final int dot = text.indexOf('.');
    return int.tryParse(dot < 0 ? text : text.substring(0, dot)) ?? 0;
  }
  return 0;
}

/// The average of a set of review documents, or null when there are none.
/// Null is not zero: the dashboard shows a dash rather than a bad score.
double? averageOfReviews(Iterable<dynamic> reviews) {
  int total = 0;
  int count = 0;
  for (final dynamic review in reviews) {
    final int value = ratingValue(review is Map ? review['rating'] : null);
    if (value >= 1 && value <= 5) {
      total += value;
      count++;
    }
  }
  return count == 0 ? null : total / count;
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
