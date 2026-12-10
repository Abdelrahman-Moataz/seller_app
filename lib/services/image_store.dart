import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Encodes a picked photo into a base64 data URI small enough to live in a
/// Firestore document. Storage is not used: on the free plan a new Firebase
/// project cannot use Cloud Storage at all.
///
/// Photos are resized to 600px wide and JPEG-compressed. If the result is still
/// heavy it is squeezed again, so a single product image stays far below the
/// 1 MiB document limit.
Future<String?> encodeProductImage(Uint8List bytes) async {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  var work = decoded.width > 600
      ? img.copyResize(decoded, width: 600, interpolation: img.Interpolation.average)
      : decoded;
  var jpg = img.encodeJpg(work, quality: 60);

  if (jpg.length > 140 * 1024) {
    work = img.copyResize(work, width: (work.width * 0.7).round());
    jpg = img.encodeJpg(work, quality: 45);
  }
  if (jpg.length > 140 * 1024) {
    work = img.copyResize(work, width: 320);
    jpg = img.encodeJpg(work, quality: 40);
  }
  return 'data:image/jpeg;base64,${base64Encode(jpg)}';
}

/// Re-encodes an existing data URI at a smaller size, for the case where a
/// product was picked with several large photos.
Future<String?> shrinkDataUri(String dataUri) async {
  final raw = dataUri.contains(',') ? dataUri.split(',').last : dataUri;
  try {
    final decoded = img.decodeImage(base64Decode(raw));
    if (decoded == null) return null;
    final small = img.copyResize(decoded,
        width: (decoded.width * 0.6).round(), interpolation: img.Interpolation.average);
    final jpg = img.encodeJpg(small, quality: 45);
    return 'data:image/jpeg;base64,${base64Encode(jpg)}';
  } catch (_) {
    return null;
  }
}
