import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'nb_golden_comparator.dart';

/// 20 × 20 = 400 pixels, so the 0.5 % noise budget is 2 pixels.
const _side = 20;

/// Encodes an opaque white image as PNG after [paint] edits its RGBA bytes.
Future<Uint8List> _png({
  void Function(Uint8List rgba)? paint,
  int width = _side,
  int height = _side,
}) async {
  final rgba = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 255);
  paint?.call(rgba);
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  return data!.buffer.asUint8List();
}

/// Lowers the red channel of the first [pixels] pixels by [delta].
void Function(Uint8List) _darken(int pixels, int delta) => (rgba) {
  for (var p = 0; p < pixels; p++) {
    rgba[p * 4] = 255 - delta;
  }
};

void main() {
  group('measureGoldenDiff', () {
    test('identical images are noise-only', () async {
      final diff = await measureGoldenDiff(await _png(), await _png());

      expect(diff!.noisyPixels, 0);
      expect(diff.visiblePixels, 0);
      expect(diff.isNoiseOnly, isTrue);
    });

    test('a pixel off by a few levels is anti-aliasing noise', () async {
      final diff = await measureGoldenDiff(
        await _png(paint: _darken(1, 10)),
        await _png(),
      );

      expect(diff!.noisyPixels, 1);
      expect(diff.visiblePixels, 0);
      expect(diff.isNoiseOnly, isTrue);
    });

    test(
      'one pixel beyond the channel tolerance is a visible change',
      () async {
        final diff = await measureGoldenDiff(
          await _png(paint: _darken(1, nbGoldenNoiseChannelDelta + 1)),
          await _png(),
        );

        expect(diff!.visiblePixels, 1);
        expect(diff.isNoiseOnly, isFalse);
      },
    );

    test('a subtle change over many pixels exceeds the noise budget', () async {
      final diff = await measureGoldenDiff(
        await _png(paint: _darken(40, 5)),
        await _png(),
      );

      expect(diff!.noisyPixels, 40);
      expect(diff.visiblePixels, 0);
      expect(diff.isNoiseOnly, isFalse);
    });

    test('a few whole-pixel edge shifts in a large image are noise', () async {
      // 200 × 100 = 20 000 pixels → edge-shift budget is 2 pixels.
      final diff = await measureGoldenDiff(
        await _png(width: 200, height: 100, paint: _darken(2, 200)),
        await _png(width: 200, height: 100),
      );

      expect(diff!.visiblePixels, 2);
      expect(diff.isNoiseOnly, isTrue);
    });

    test('edge shifts beyond the budget are a visible change', () async {
      final diff = await measureGoldenDiff(
        await _png(width: 200, height: 100, paint: _darken(3, 200)),
        await _png(width: 200, height: 100),
      );

      expect(diff!.visiblePixels, 3);
      expect(diff.isNoiseOnly, isFalse);
    });

    test('images of different sizes cannot be compared', () async {
      final diff = await measureGoldenDiff(
        await _png(width: _side + 1),
        await _png(),
      );

      expect(diff, isNull);
    });
  });
}
