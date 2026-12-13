import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:storage_client/storage_client.dart' show FileOptions;

import 'package:emart_seller/const/backend.dart';
import 'package:emart_seller/services/store.dart';

/// The three things a photo upload touches, behind seams so a test can watch
/// what would be sent without a backend: which shop's folder it goes to, the
/// upload itself, and the public URL the row keeps.
///
/// The app leaves all three as they are; a test replaces them.
class ImageStore {
  /// The signed-in shop's id, or null.
  static String? Function() uid = () => Store.uid;

  /// Uploads bytes to a path in the product-images bucket and returns the path.
  static Future<String> Function(String path, Uint8List bytes, String contentType)
      upload = _upload;

  /// The URL a stored object is read from.
  static String Function(String path) publicUrl = _publicUrl;

  static Future<String> _upload(
      String path, Uint8List bytes, String contentType) async {
    await supabase.storage.from('product-images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return path;
  }

  static String _publicUrl(String path) =>
      supabase.storage.from('product-images').getPublicUrl(path);
}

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
    final String? me = ImageStore.uid();
    if (me == null) return null;
    // products/<shop id>/<file>: the bucket's policy lets a shop write only
    // inside its own folder.
    final String path =
        'products/$me/${DateTime.now().microsecondsSinceEpoch}.jpg';
    final String stored =
        await ImageStore.upload(path, Uint8List.fromList(jpg), 'image/jpeg');
    return ImageStore.publicUrl(stored);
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
