import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

class AvatarImageProcessor {
  static const int maxBytes = 204800;
  static const List<int> _candidateSizes = [256, 192, 160, 128];

  static Future<Uint8List?> toSquarePng(Uint8List sourceBytes) async {
    ui.Codec? codec;
    ui.Image? decoded;
    try {
      codec = await ui.instantiateImageCodec(sourceBytes);
      final frame = await codec.getNextFrame();
      decoded = frame.image;

      final cropSize = math.min(decoded.width, decoded.height).toDouble();
      final srcRect = ui.Rect.fromLTWH(
        (decoded.width - cropSize) / 2,
        (decoded.height - cropSize) / 2,
        cropSize,
        cropSize,
      );

      // Re-encoding through a Canvas strips EXIF/GPS metadata and steps down size if needed.
      for (final targetSize in _candidateSizes) {
        final dstSize = targetSize.toDouble();
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawImageRect(
          decoded,
          srcRect,
          ui.Rect.fromLTWH(0, 0, dstSize, dstSize),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        final picture = recorder.endRecording();
        final resized = await picture.toImage(targetSize, targetSize);
        final byteData =
            await resized.toByteData(format: ui.ImageByteFormat.png);
        resized.dispose();
        picture.dispose();

        if (byteData != null) {
          final result = byteData.buffer.asUint8List();
          if (result.lengthInBytes <= maxBytes) {
            return result;
          }
        }
      }
      return null;
    } finally {
      decoded?.dispose();
      codec?.dispose();
    }
  }
}
