// Generates the app's duotone brand assets as PNGs — no Flutter test or
// design tool required. Run with: dart run tool/generate_icons.dart
//
// Brand: diagonal yellow (#FACC15) -> violet (#7C3AED) gradient, deep-indigo
// (#1E1B4B) sparkle glyph — matches the app's liquid-glass palette.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const _yellow = [250, 206, 21]; // #FACC15
const _violet = [124, 58, 237]; // #7C3AED
const _indigo = [30, 27, 75]; // #1E1B4B

void main() {
  _writeIcon(1024, 'assets/icon.png');
  _writeForeground();
  _writeSplashLogo();
  _writeWindowsIcon();
  stdout.writeln('Brand assets written to assets/');
}

img.Image _canvas(int size) => img.Image(width: size, height: size);

void _writePng(img.Image image, String path) {
  File(path).writeAsBytesSync(img.encodePng(image));
}

/// 4-point sparkle (✦) mask: radius boundary follows cos(2θ) so the shape
/// has sharp points on the axes and concave edges between them.
bool _sparkle(double nx, double ny, double fullness) {
  final r = math.sqrt(nx * nx + ny * ny);
  if (r >= 1) return false;
  final theta = math.atan2(ny, nx);
  final boundary = math.pow(math.max(math.cos(2 * theta), 0), fullness);
  return r < boundary;
}

/// Signed distance to a rounded rect centred on the canvas.
double _roundedRectSdf(
  double x,
  double y,
  double size,
  double radius,
) {
  final half = size / 2;
  final qx = (x - half).abs() - (half - radius);
  final qy = (y - half).abs() - (half - radius);
  final ox = math.max(qx, 0).toDouble();
  final oy = math.max(qy, 0).toDouble();
  final ix = math.min(math.max(qx, qy), 0).toDouble();
  return math.sqrt(ox * ox + oy * oy) + ix - radius;
}

img.Image _iconImage(int size) {
  final radius = size * 0.2227; // ~228/1024
  final image = _canvas(size);
  final cx = size / 2;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (_roundedRectSdf(x + 0.5, y + 0.5, size.toDouble(), radius) > 0) {
        continue; // transparent corner
      }
      // Diagonal gradient yellow -> violet.
      final t = ((x + y) / (2 * size)).clamp(0.0, 1.0);
      var r = (_yellow[0] + (_violet[0] - _yellow[0]) * t).round();
      var g = (_yellow[1] + (_violet[1] - _yellow[1]) * t).round();
      var b = (_yellow[2] + (_violet[2] - _yellow[2]) * t).round();

      // Indigo sparkle, ~58% of canvas, slightly flattened vertically.
      final nx = (x + 0.5 - cx) / (size * 0.29);
      final ny = (y + 0.5 - cx) / (size * 0.26);
      if (_sparkle(nx, ny, 0.72)) {
        r = _indigo[0];
        g = _indigo[1];
        b = _indigo[2];
      }
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }
  return image;
}

void _writeIcon(int size, String path) =>
    _writePng(_iconImage(size), path);

/// Windows .ico embedding PNG frames (supported since Vista). Emits 16/32/
/// 48/256 px frames from the same rendered mark.
void _writeWindowsIcon() {
  final pngs = [
    for (final s in [16, 32, 48, 256]) img.encodePng(_iconImage(s)),
  ];
  final sizes = [16, 32, 48, 256];

  final out = BytesBuilder();
  // ICONDIR: reserved=0, type=1, count
  out.add([0, 0, 1, 0, sizes.length & 0xFF, (sizes.length >> 8) & 0xFF]);
  var offset = 6 + 16 * sizes.length;
  for (var i = 0; i < sizes.length; i++) {
    final s = sizes[i];
    out.add([
      s >= 256 ? 0 : s, // width (0 = 256)
      s >= 256 ? 0 : s, // height
      0, // palette
      0, // reserved
      1, 0, // planes
      32, 0, // bpp
      pngs[i].length & 0xFF,
      (pngs[i].length >> 8) & 0xFF,
      (pngs[i].length >> 16) & 0xFF,
      (pngs[i].length >> 24) & 0xFF,
      offset & 0xFF,
      (offset >> 8) & 0xFF,
      (offset >> 16) & 0xFF,
      (offset >> 24) & 0xFF,
    ]);
    offset += pngs[i].length;
  }
  for (final png in pngs) {
    out.add(png);
  }
  File('windows/runner/resources/app_icon.ico')
      .writeAsBytesSync(out.toBytes());
}

void _writeForeground() {
  const size = 1024;
  final image = _canvas(size);
  final cx = size / 2;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final nx = (x + 0.5 - cx) / (size * 0.30);
      final ny = (y + 0.5 - cx) / (size * 0.27);
      if (_sparkle(nx, ny, 0.72)) {
        image.setPixelRgba(x, y, _yellow[0], _yellow[1], _yellow[2], 255);
      }
    }
  }
  _writePng(image, 'assets/icon_foreground.png');
}

void _writeSplashLogo() {
  const size = 512;
  final image = _canvas(size);
  final cx = size / 2;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final nx = (x + 0.5 - cx) / (size * 0.26);
      final ny = (y + 0.5 - cx) / (size * 0.23);
      if (_sparkle(nx, ny, 0.72)) {
        image.setPixelRgba(x, y, _yellow[0], _yellow[1], _yellow[2], 255);
      }
    }
  }
  _writePng(image, 'assets/splash_logo.png');
}
