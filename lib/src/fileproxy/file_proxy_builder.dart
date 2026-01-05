import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Image format options.
enum ImageFormat {
  jpg,
  png,
  webp,
}

/// Fit mode for image cropping.
enum FitMode {
  cover,
  contain,
}

/// Video quality version.
enum VideoVersion {
  low,
  medium,
  high,
}

/// Fluent builder for constructing FileProxy URLs.
///
/// Example:
/// ```dart
/// final url = FileProxyBuilder('asset-uuid', 'image.jpg')
///   .width(800)
///   .height(600)
///   .quality(85)
///   .format(ImageFormat.webp)
///   .build();
///
/// // Result: https://files.fairu.app/asset-uuid/image.jpg?width=800&height=600&quality=85&format=webp
/// ```
class FileProxyBuilder {
  final String id;
  final String name;
  final String _baseUrl;

  int? _width;
  int? _height;
  int? _quality;
  ImageFormat? _format;
  FitMode? _fit;
  String? _focal;
  bool _raw = false;
  bool _processSvg = false;
  VideoVersion? _version;
  String? _timestamp;
  String? _signature;
  String? _signatureDate;

  /// Default FileProxy base URL.
  static const defaultBaseUrl = 'https://files.fairu.app';

  FileProxyBuilder(this.id, this.name, {String? baseUrl})
      : _baseUrl = baseUrl ?? defaultBaseUrl;

  /// Set the width in pixels (1-6000).
  FileProxyBuilder width(int value) {
    if (value < 1 || value > 6000) {
      throw ArgumentError('Width must be between 1 and 6000');
    }
    _width = value;
    return this;
  }

  /// Set the height in pixels (1-6000).
  FileProxyBuilder height(int value) {
    if (value < 1 || value > 6000) {
      throw ArgumentError('Height must be between 1 and 6000');
    }
    _height = value;
    return this;
  }

  /// Set dimensions (width and height).
  FileProxyBuilder dimensions(int width, int height) {
    this.width(width);
    this.height(height);
    return this;
  }

  /// Set the quality (1-100, default: 95).
  FileProxyBuilder quality(int value) {
    if (value < 1 || value > 100) {
      throw ArgumentError('Quality must be between 1 and 100');
    }
    _quality = value;
    return this;
  }

  /// Set the output format.
  FileProxyBuilder format(ImageFormat value) {
    _format = value;
    return this;
  }

  /// Set the fit mode for cropping.
  FileProxyBuilder fit(FitMode value) {
    _fit = value;
    return this;
  }

  /// Set the focal point for smart cropping.
  ///
  /// [x] - X position (0-100%)
  /// [y] - Y position (0-100%)
  /// [zoom] - Zoom multiplier (1.0-100.0)
  FileProxyBuilder focal(num x, num y, {num zoom = 1}) {
    if (x < 0 || x > 100) {
      throw ArgumentError('Focal X must be between 0 and 100');
    }
    if (y < 0 || y > 100) {
      throw ArgumentError('Focal Y must be between 0 and 100');
    }
    if (zoom < 1 || zoom > 100) {
      throw ArgumentError('Focal zoom must be between 1 and 100');
    }
    _focal = '$x-$y-$zoom';
    return this;
  }

  /// Set focal point from a string (e.g., "50-30-1.5" or "50,50").
  FileProxyBuilder focalFromString(String? value) {
    if (value == null || value.isEmpty) return this;

    // Handle comma-separated format (e.g., "50,50")
    if (value.contains(',')) {
      final parts = value.split(',');
      if (parts.length >= 2) {
        final x = num.tryParse(parts[0]);
        final y = num.tryParse(parts[1]);
        if (x != null && y != null) {
          return focal(x, y);
        }
      }
    }

    // Handle dash-separated format (e.g., "50-30-1.5")
    if (value.contains('-')) {
      final parts = value.split('-');
      if (parts.length >= 2) {
        final x = num.tryParse(parts[0]);
        final y = num.tryParse(parts[1]);
        final zoom = parts.length > 2 ? num.tryParse(parts[2]) : 1;
        if (x != null && y != null && zoom != null) {
          return focal(x, y, zoom: zoom);
        }
      }
    }

    return this;
  }

  /// Return raw/original file without processing.
  FileProxyBuilder raw([bool value = true]) {
    _raw = value;
    return this;
  }

  /// Process SVG to raster WebP.
  FileProxyBuilder processSvg([bool value = true]) {
    _processSvg = value;
    return this;
  }

  /// Set video quality version.
  FileProxyBuilder version(VideoVersion value) {
    _version = value;
    return this;
  }

  /// Set video timestamp for frame extraction.
  ///
  /// [value] - Timestamp in format HH:MM:SS.mmm
  FileProxyBuilder timestamp(String value) {
    _timestamp = value;
    return this;
  }

  /// Set timestamp from seconds.
  FileProxyBuilder timestampFromSeconds(num seconds) {
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final secs = (seconds % 60).floor();
    final ms = ((seconds % 1) * 1000).round();

    final hh = hours.toString().padLeft(2, '0');
    final mm = minutes.toString().padLeft(2, '0');
    final ss = secs.toString().padLeft(2, '0');
    final mmm = ms.toString().padLeft(3, '0');

    return timestamp('$hh:$mm:$ss.$mmm');
  }

  /// Sign the URL for protected files using HMAC-SHA256.
  FileProxyBuilder sign(String secretKey) {
    final now = (DateTime.now().millisecondsSinceEpoch / 1000).floor();
    final pathToSign = '/$id/$name';
    final stringToSign = '$pathToSign$now';

    final key = utf8.encode(secretKey);
    final data = utf8.encode(stringToSign);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(data);

    _signature = digest.toString();
    _signatureDate = now.toString();

    return this;
  }

  /// Set a pre-computed signature.
  FileProxyBuilder withSignature(String signature, dynamic signatureDate) {
    _signature = signature;
    _signatureDate = signatureDate.toString();
    return this;
  }

  /// Build the URL string.
  String build() {
    final path = '$_baseUrl/$id/${Uri.encodeComponent(name)}';
    final queryParams = _buildQueryString();

    if (queryParams.isNotEmpty) {
      return '$path?$queryParams';
    }

    return path;
  }

  String _buildQueryString() {
    final entries = <String>[];

    if (_width != null) entries.add('width=$_width');
    if (_height != null) entries.add('height=$_height');
    if (_quality != null) entries.add('quality=$_quality');
    if (_format != null) entries.add('format=${_format!.name}');
    if (_fit != null) entries.add('fit=${_fit!.name}');
    if (_focal != null) entries.add('focal=$_focal');
    if (_raw) entries.add('raw=true');
    if (_processSvg) entries.add('process_svg=true');
    if (_version != null) entries.add('version=${_version!.name.toUpperCase()}');
    if (_timestamp != null) {
      entries.add('timestamp=${Uri.encodeComponent(_timestamp!)}');
    }
    if (_signature != null) {
      entries.add('signature=${Uri.encodeComponent(_signature!)}');
    }
    if (_signatureDate != null) {
      entries.add('signature_date=$_signatureDate');
    }

    return entries.join('&');
  }

  @override
  String toString() => build();
}

/// Create a new FileProxyBuilder.
///
/// Example:
/// ```dart
/// final url = fileProxy('asset-uuid', 'image.jpg')
///   .width(800)
///   .format(ImageFormat.webp)
///   .build();
/// ```
FileProxyBuilder fileProxy(String id, String name, {String? baseUrl}) {
  return FileProxyBuilder(id, name, baseUrl: baseUrl);
}

/// Utility functions for FileProxy.
class FileProxyUtils {
  static const _defaultBaseUrl = 'https://files.fairu.app';

  /// Build a meta URL for getting image dimensions.
  static String meta(String id, {String baseUrl = _defaultBaseUrl}) {
    return '$baseUrl/meta/$id';
  }

  /// Build an HLS video streaming URL.
  static String hls(
    String tenantId,
    String assetId,
    String path, {
    String baseUrl = _defaultBaseUrl,
  }) {
    return '$baseUrl/hls/$tenantId/$assetId/$path';
  }

  /// Build an HLS decryption key URL.
  static String hlsKey(
    String id,
    VideoVersion quality,
    String filename, {
    String baseUrl = _defaultBaseUrl,
  }) {
    return '$baseUrl/hls/key/$id/${quality.name.toUpperCase()}/$filename';
  }
}
