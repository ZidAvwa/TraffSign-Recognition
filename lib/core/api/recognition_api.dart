import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Where the Django backend lives. The address is saved on the phone, so it can
/// be changed in the About screen without rebuilding the app.
class ApiConfig {
  ApiConfig._();

  /// Works with a USB cable after:  adb reverse tcp:8000 tcp:8000
  static const String defaultUrl = 'http://127.0.0.1:8000';

  /// The first request can take a while because the server loads the model.
  static const Duration timeout = Duration(seconds: 60);

  static const _prefsKey = 'server_url';
  static String _baseUrl = defaultUrl;

  static String get baseUrl => _baseUrl;

  /// "192.168.1.13" -> "http://192.168.1.13:8000", trailing "/" removed.
  static String normalize(String input) {
    var url = input.trim();
    if (url.isEmpty) return defaultUrl;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    final uri = Uri.tryParse(url);
    if (uri != null && uri.scheme == 'http' && !uri.hasPort) {
      url = '$url:8000';
    }
    return url;
  }

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _baseUrl = prefs.getString(_prefsKey) ?? defaultUrl;
    } catch (_) {
      _baseUrl = defaultUrl;
    }
  }

  static Future<void> save(String input) async {
    _baseUrl = normalize(input);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, _baseUrl);
    } catch (_) {
      // Keep the value in memory even if saving fails.
    }
  }
}

class SignBox {
  const SignBox(this.x, this.y, this.w, this.h);

  final int x, y, w, h;

  factory SignBox.fromJson(Map<String, dynamic> j) => SignBox(
        (j['x'] as num).toInt(),
        (j['y'] as num).toInt(),
        (j['w'] as num).toInt(),
        (j['h'] as num).toInt(),
      );
}

class SignResult {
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

  final String classId; // e.g. "II-2"
  final String name; // e.g. "Stop"
  final String category; // Priority / Prohibition / Mandatory / Warning
  final String action; // what the driver should do
  final String color; // measured: red / blue / yellow / unknown
  final String shape; // measured: circle / octagon / triangle_down / ...
  final double confidence; // 0..1, share of the K neighbours that agree
  final double distance; // KNN distance, smaller = more similar
  final SignBox box;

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
  const RecognitionResponse({
    required this.recognized,
    required this.message,
    required this.imageWidth,
    required this.imageHeight,
    required this.detected,
    required this.rejected,
    required this.processingMs,
    required this.results,
    this.annotatedImage,
  });

  final bool recognized;
  final String message;
  final int imageWidth, imageHeight; // the box coordinates refer to this size
  final int detected; // candidate boxes found by the detector
  final int rejected; // candidates the classifier refused to name
  final int processingMs;
  final List<SignResult> results; // most reliable first
  final Uint8List? annotatedImage;

  SignResult? get best => results.isEmpty ? null : results.first;

  factory RecognitionResponse.fromJson(Map<String, dynamic> j) {
    final b64 = j['annotated_image'] as String?;
    return RecognitionResponse(
      recognized: j['recognized'] as bool,
      message: j['message'] as String,
      imageWidth: (j['image_width'] as num).toInt(),
      imageHeight: (j['image_height'] as num).toInt(),
      detected: (j['detected'] as num).toInt(),
      rejected: (j['rejected'] as num).toInt(),
      processingMs: (j['processing_ms'] as num).toInt(),
      results: (j['results'] as List<dynamic>)
          .map((e) => SignResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      annotatedImage: b64 == null ? null : base64Decode(b64),
    );
  }
}

/// Carries a message that is safe to show to the user.
class RecognitionException implements Exception {
  const RecognitionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RecognitionApi {
  RecognitionApi._();

  // Lets ngrok tunnels skip their browser warning page. Harmless otherwise.
  static const _headers = {'ngrok-skip-browser-warning': '1'};

  /// True if the server answers and the model is loaded.
  static Future<bool> isServerReady() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/api/health/'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Uploads [photo] and returns what the server found.
  static Future<RecognitionResponse> recognize(File photo) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/predict/');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_headers)
      ..files.add(await http.MultipartFile.fromPath('image', photo.path));

    try {
      final streamed = await request.send().timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamed);

      dynamic body;
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw RecognitionException(
            'The server sent an unreadable answer (code ${response.statusCode}). '
            'Check the address in About.');
      }

      if (response.statusCode != 200) {
        final msg = (body is Map && body['error'] != null)
            ? body['error'].toString()
            : 'Server error (code ${response.statusCode}).';
        throw RecognitionException(msg);
      }
      return RecognitionResponse.fromJson(body as Map<String, dynamic>);
    } on SocketException {
      throw RecognitionException(
          'Cannot reach the server at ${ApiConfig.baseUrl}. Check that the '
          'server is running and the address in About is correct.');
    } on TimeoutException {
      throw const RecognitionException(
          'The server took too long to answer. Please try again.');
    } on http.ClientException {
      throw RecognitionException(
          'Cannot reach the server at ${ApiConfig.baseUrl}. Check the address '
          'in About.');
    }
  }
}
