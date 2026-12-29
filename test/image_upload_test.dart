// Product image upload still works.
//
// The photo path is pick, shrink, upload to the product-images bucket, and keep
// the URL on the row. A real PNG goes through the same code the app uses, with
// the upload replaced by a recorder, so what is checked is what would actually
// be sent: a JPEG no wider than 600px, under the size the app promises, in the
// shop's own folder, and the row gets the public URL of that object.

import 'dart:convert';
import 'dart:typed_data';

import 'package:emart_seller/services/image_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A photo-shaped PNG: 1200x900 with real content, not a blank canvas.
Uint8List _photo() {
  final img.Image canvas = img.Image(width: 1200, height: 900);
  for (int y = 0; y < canvas.height; y++) {
    for (int x = 0; x < canvas.width; x++) {
      canvas.setPixelRgba(x, y, (x * 255) ~/ canvas.width,
          (y * 255) ~/ canvas.height,
          ((x + y) * 255) ~/ (canvas.width + canvas.height), 255);
    }
  }
  return Uint8List.fromList(img.encodePng(canvas));
}

const String shopId = '11111111-2222-3333-4444-555555555555';

/// Replaces the three things an upload touches, and records what was sent.
class _Recorder {
  String? path;
  Uint8List? bytes;
  String? contentType;
  int uploads = 0;

  void install({String? uid = shopId}) {
    uploads = 0;
    path = null;
    bytes = null;
    contentType = null;
    ImageStore.uid = () => uid;
    ImageStore.upload = (String p, Uint8List b, String type) async {
      uploads++;
      path = p;
      bytes = b;
      contentType = type;
      return p;
    };
    ImageStore.publicUrl = (String p) => 'https://example.test/product-images/$p';
  }

  void remove() {
    ImageStore.uid = () => null;
    ImageStore.upload = (String p, Uint8List b, String t) async => p;
    ImageStore.publicUrl = (String p) => p;
  }
}

void main() {
  final _Recorder sent = _Recorder();

  setUp(sent.install);
  tearDown(sent.remove);

  test('a picked photo is shrunk, uploaded, and the row gets its URL', () async {
    final Uint8List png = _photo();
    final String? url = await encodeProductImage(png);

    expect(url, isNotNull);
    expect(sent.uploads, 1, reason: 'exactly one object per photo');
    // The row keeps a URL, not a data URI.
    expect(url!.startsWith('https://example.test/product-images/products/'), isTrue);
    expect(url.contains('data:'), isFalse);

    // It went into this shop's own folder, which is the only place the bucket's
    // policy allows.
    expect(sent.path, startsWith('products/$shopId/'));
    expect(sent.contentType, 'image/jpeg');

    final img.Image? back = img.decodeJpg(sent.bytes!);
    expect(back, isNotNull, reason: 'the uploaded bytes must be a JPEG');
    // Resized to the 600px the app promises, not the 1200px it started at.
    expect(back!.width, lessThanOrEqualTo(600));
    expect(sent.bytes!.length, lessThan(200 * 1024));
  });

  test('an oversized photo is squeezed before it is uploaded', () async {
    final img.Image big = img.Image(width: 2400, height: 1800);
    for (int y = 0; y < big.height; y++) {
      for (int x = 0; x < big.width; x++) {
        big.setPixelRgba(x, y, (x * 7) % 255, (y * 11) % 255, (x * y) % 255, 255);
      }
    }
    final String? url =
        await encodeProductImage(Uint8List.fromList(img.encodePng(big)));
    expect(url, isNotNull);
    expect(sent.bytes!.length, lessThan(200 * 1024));
    expect(img.decodeJpg(sent.bytes!)!.width, lessThanOrEqualTo(600));
  });

  test('a signed-out shop uploads nothing', () async {
    sent.install(uid: null);
    final String? url = await encodeProductImage(_photo());
    expect(url, isNull);
    expect(sent.uploads, 0, reason: 'nothing to attach the photo to');
  });

  test('something that is not an image is refused, not stored', () async {
    final String? url =
        await encodeProductImage(Uint8List.fromList(utf8.encode('not a photo')));
    expect(url, isNull);
    expect(sent.uploads, 0);
  });
}
