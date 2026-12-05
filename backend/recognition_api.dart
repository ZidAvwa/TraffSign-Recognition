// lib/core/api/recognition_api.dart
//
// Talks to the Django backend. Needs the `http` package:
//   flutter pub add http
//
// Put the photo through image_picker with maxWidth/maxHeight 1920 so the
// upload stays small but the signs stay big enough to detect:
//   picker.pickImage(source: ..., maxWidth: 1920, maxHeight: 1920, imageQuality: 85);

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiConfig {
  /// Laptop's IP on the same Wi-Fi / hotspot as the phone (run `ipconfig`).
  /// Android emulator: use 'http://10.0.2.2:8000' instead.
  static const String baseUrl = 'http://192.168.1.5:8000';

  /// First request can take a few seconds while the server loads the model.
  static const Duration timeout = Duration(seconds: 60);
}

class SignBox {
  final int x, y, w, h;
  const SignBox(this.x, this.y, this.w, this.h);

  factory SignBox.fromJson(Map<String, dynamic> j) => SignBox(
        (j['x'] as num).toInt(),
        (j['y'] as num).toInt(),
        (j['w'] as num).toInt(),
        (j['h'] as num).toInt(),
      );
}

class SignResult {
  final String classId; // e.g. "II-2"
  final String name; // e.g. "Stop"
  final String category; // Priority / Prohibition / Mandatory / Warning
  final String action; // what the driver should do
  final String color; // red / blue / yellow / unknown
  final String shape; // circle / octagon / triangle_down / ...
  final double confidence; // 0..1 share of the K neighbours that agree
  final double distance; // KNN distance, smaller = more similar
  final SignBox box;

  const SignResult({
    required this.classId,
    required this.name,
    required this.category,
    required this.action,
    required this.color,
    required this.shape,
    required this.confidence,
    required this.distance,
    required this.box,
  });

  factory SignResult.fromJson(Map<String, dynamic> j) => SignResult(
        classId: j['class_id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        action: j['action'] as String,
        color: j['color'] as String,
        shape: j['shape'] as String,
        confidence: (j['confidence'] as num).toDouble(),
        distance: (j['distance'] as num).toDouble(),
        box: SignBox.fromJson(j['box'] as Map<String, dynamic>),
      );
}

class RecognitionResponse {
  final bool recognized;
  final String message;
  final int imageWidth, imageHeight; // box coordinates refer to this size
  final int processingMs;
  final SignResult? best; // most reliable sign, null if none
  final List<SignResult> results;
  final Uint8List? annotatedImage; // JPEG with boxes, only if requested

  const RecognitionResponse({
    required this.recognized,
    required this.message,
    required this.imageWidth,
    required this.imageHeight,
    required this.processingMs,
    required this.best,
    required this.results,
    this.annotatedImage,
  });

  factory RecognitionResponse.fromJson(Map<String, dynamic> j) {
    final list = (j['results'] as List<dynamic>)
        .map((e) => SignResult.fromJson(e as Map<String, dynamic>))
        .toList();
    final b64 = j['annotated_image'] as String?;
    return RecognitionResponse(
      recognized: j['recognized'] as bool,
      message: j['message'] as String,
      imageWidth: (j['image_width'] as num).toInt(),
      imageHeight: (j['image_height'] as num).toInt(),
      processingMs: (j['processing_ms'] as num).toInt(),
      best: j['best'] == null
          ? null
          : SignResult.fromJson(j['best'] as Map<String, dynamic>),
      results: list,
      annotatedImage: b64 == null ? null : base64Decode(b64),
    );
  }
}

/// Thrown with a message that is safe to show to the user.
class RecognitionException implements Exception {
  final String message;
  const RecognitionException(this.message);
  @override
  String toString() => message;
}

class RecognitionApi {
  /// Quick connection check. Returns true if the server and the model are OK.
  static Future<bool> isServerReady() async {
    try {
      final r = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/api/health/'))
          .timeout(const Duration(seconds: 8));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Uploads [photo] and returns the recognition result.
  static Future<RecognitionResponse> recognize(
    File photo, {
    bool annotated = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/predict/');
    final request = http.MultipartRequest('POST', uri)
      ..fields['annotated'] = annotated ? '1' : '0'
      ..files.add(await http.MultipartFile.fromPath('image', photo.path));

    try {
      final streamed = await request.send().timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode != 200) {
        final msg = (body is Map && body['error'] != null)
            ? body['error'].toString()
            : 'Server error (${response.statusCode}).';
        throw RecognitionException(msg);
      }
      return RecognitionResponse.fromJson(body as Map<String, dynamic>);
    } on SocketException {
      throw const RecognitionException(
          'Cannot reach the server. Check that the phone and the laptop are '
          'on the same Wi-Fi and that the server is running.');
    } on TimeoutException {
      throw const RecognitionException(
          'The server took too long to answer. Please try again.');
    } on FormatException {
      throw const RecognitionException('The server sent an unreadable answer.');
    }
  }
}
