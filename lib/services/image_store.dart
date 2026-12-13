import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:storage_client/storage_client.dart' show FileOptions;

import 'package:emart_seller/const/backend.dart';
import 'package:emart_seller/services/store.dart';

/// Shrinks a picked photo and uploads it, returning its URL.
///
/// It used to return a base64 data URI because the old backend had no file
/// storage on this plan. The photo now goes to the product-images bucket under
/// this shop's own folder - the only path the bucket's policy allows - and the
/// row keeps the URL. Photos are resized to 600px wide and JPEG-compressed
/// before they go up, which is what keeps a shop's storage small.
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

  try {
    final String? me = Store.uid;
    if (me == null) return null;
    final String path =
        'products/$me/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await supabase.storage.from('product-images').uploadBinary(
          path,
          Uint8List.fromList(jpg),
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
        );
    return supabase.storage.from('product-images').getPublicUrl(path);
  } catch (_) {
    return null;
  }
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
