// Product image upload still works.
//
// The seller build changed the palette, the routing and the document reads. The
// photo path - pick, encode, save into the product document - must not have
// moved with them, so it is checked here rather than by eye: a real PNG goes
// through the same encoder the app uses, and the result has to be a data URI
// that decodes back to an image and stays far below the document limit.

import 'dart:convert';
import 'dart:typed_data';

import 'package:emart_seller/services/image_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A photo-shaped PNG: 1200x900 with real content, not a blank canvas.
Uint8List _photo() {
  final img.Image canvas = img.Image(1200, 900);
  for (int y = 0; y < canvas.height; y++) {
    for (int x = 0; x < canvas.width; x++) {
      canvas.setPixelRgba(x, y, (x * 255) ~/ canvas.width,
          (y * 255) ~/ canvas.height,
          ((x + y) * 255) ~/ (canvas.width + canvas.height));
    }
  }
  return Uint8List.fromList(img.encodePng(canvas));
}

void main() {
  test('a picked photo becomes a data URI the document can hold', () async {
    final Uint8List png = _photo();
    final String? encoded = await encodeProductImage(png);

    expect(encoded, isNotNull);
    expect(encoded!.startsWith('data:image/jpeg;base64,'), isTrue);

    final Uint8List jpeg =
        base64Decode(encoded.split(',').last);
    final img.Image? back = img.decodeJpg(jpeg);
    expect(back, isNotNull, reason: 'the stored bytes must decode as an image');
    // Resized to the 600px the app promises, not the 1200px it started at.
    expect(back!.width, lessThanOrEqualTo(600));
    // Far below Firestore's 1 MiB document limit.
    expect(encoded.length, lessThan(200 * 1024));
  });

  test('an oversized photo is squeezed until it fits', () async {
    final img.Image big = img.Image(2400, 1800);
    for (int y = 0; y < big.height; y++) {
      for (int x = 0; x < big.width; x++) {
        big.setPixelRgba(x, y, (x * 7) % 255, (y * 11) % 255, (x * y) % 255);
      }
    }
    final String? encoded =
        await encodeProductImage(Uint8List.fromList(img.encodePng(big)));
    expect(encoded, isNotNull);
    expect(encoded!.length, lessThan(200 * 1024));
  });

  test('something that is not an image is refused, not stored', () async {
    final String? encoded =
        await encodeProductImage(Uint8List.fromList(utf8.encode('not a photo')));
    expect(encoded, isNull);
  });
}
