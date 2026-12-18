import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

/// Largest per-channel difference (0–255) that still counts as anti-aliasing
/// noise.
///
/// The same CI golden rendered on Windows and on the Linux CI runner differed
/// on 0.08 % of its pixels by at most 10 levels: Skia rounds anti-aliased
/// edges (curved icon strokes, shapes at fractional positions) slightly
/// differently per CPU. Real regressions (moved edges, other colour tokens)
/// change pixels by far more.
const int nbGoldenNoiseChannelDelta = 24;

/// Largest share of pixels that may differ by noise alone.
///
/// A small change spread over a large area, such as a slightly different
/// background token, touches far more pixels and still fails.
const double nbGoldenNoiseBudget = 0.005;

/// Largest share of pixels that may differ by MORE than
/// [nbGoldenNoiseChannelDelta] (whole-pixel edge shifts).
///
/// A glyph missing from the test font (such as `₹`) is drawn with each OS's
/// fallback font, so the text edge after it can land one pixel column over on
/// the Linux CI runner: a few hundred pixels in a multi-megapixel golden
/// (0.004–0.008 % seen). A moved or recoloured component changes far more.
const double nbGoldenEdgeShiftBudget = 0.0001;

/// Pixel differences between a rendered golden and its master image.
final class GoldenPixelDiff {
  /// Creates a summary of the differing pixels.
  const new({
    required this.totalPixels,
    required this.noisyPixels,
    required this.visiblePixels,
  });

  /// Pixels in each image.
  final int totalPixels;

  /// Pixels that differ by at most [nbGoldenNoiseChannelDelta] on every
  /// channel.
  final int noisyPixels;

  /// Pixels that differ by more than [nbGoldenNoiseChannelDelta] on at least
  /// one channel.
  final int visiblePixels;

  /// Whether the images differ only by sparse edge noise: low-amplitude
  /// anti-aliasing plus at most a tiny share of whole-pixel edge shifts.
  bool get isNoiseOnly =>
      visiblePixels <= totalPixels * nbGoldenEdgeShiftBudget &&
      noisyPixels + visiblePixels <= totalPixels * nbGoldenNoiseBudget;
}

/// Compares two encoded images pixel by pixel.
///
/// Returns `null` when the images have different sizes.
Future<GoldenPixelDiff?> measureGoldenDiff(
  List<int> test,
  List<int> master,
) async {
  final a = await _decodeRgba(test);
  final b = await _decodeRgba(master);
  if (a.width != b.width || a.height != b.height) return null;

  var noisy = 0;
  var visible = 0;
  for (var i = 0; i < a.pixels.length; i += 4) {
    var delta = 0;
    for (var channel = i; channel < i + 4; channel++) {
      final d = (a.pixels[channel] - b.pixels[channel]).abs();
      if (d > delta) delta = d;
    }
    if (delta > nbGoldenNoiseChannelDelta) {
      visible++;
    } else if (delta > 0) {
      noisy++;
    }
  }
  return GoldenPixelDiff(
    totalPixels: a.width * a.height,
    noisyPixels: noisy,
    visiblePixels: visible,
  );
}

Future<({int width, int height, Uint8List pixels})> _decodeRgba(
  List<int> encoded,
) async {
  final codec = await ui.instantiateImageCodec(Uint8List.fromList(encoded));
  final frame = await codec.getNextFrame();
  final image = frame.image;
  try {
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) {
      throw StateError('Could not read the pixels of a golden image.');
    }
    return (
      width: image.width,
      height: image.height,
      pixels: data.buffer.asUint8List(),
    );
  } finally {
    image.dispose();
    codec.dispose();
  }
}

/// [LocalFileComparator] that tolerates anti-aliasing noise in CI goldens.
///
/// CI goldens (`goldens/ci/`) are committed from one OS and checked on
/// another, so their edges may differ by a few levels (see
/// [nbGoldenNoiseChannelDelta] and [nbGoldenNoiseBudget]). Platform goldens
/// are only compared on the machine that made them and stay exact.
class NbGoldenComparator extends LocalFileComparator {
  /// Creates a comparator for the golden files next to [testFile].
  new(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final goldenBytes = await getGoldenBytes(golden);
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      goldenBytes,
    );
    try {
      if (result.passed ||
          await _isCiNoise(result, imageBytes, goldenBytes, golden)) {
        return true;
      }
      throw FlutterError(await generateFailureOutput(result, golden, basedir));
    } finally {
      result.dispose();
    }
  }

  Future<bool> _isCiNoise(
    ComparisonResult result,
    List<int> test,
    List<int> master,
    Uri golden,
  ) async {
    if (!golden.pathSegments.contains('ci') ||
        result.diffPercent > nbGoldenNoiseBudget) {
      return false;
    }
    final diff = await measureGoldenDiff(test, master);
    return diff?.isNoiseOnly ?? false;
  }
}
