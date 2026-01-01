import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class Api {
  static String get baseUrl {
    // Android emulator uses 10.0.2.2 to reach host machine
    if (kIsWeb) return 'http://127.0.0.1:8000';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    } catch (_) {}
    return 'http://127.0.0.1:8000';
  }

  /// Fetch listings from backend. Returns list of maps matching listing shape.
  static Future<List<Map<String, dynamic>>> fetchListings() async {
  final uri = Uri.parse('$baseUrl/api/v1/listings/');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final List listings = body['listings'] ?? [];
      return listings.map((e) => Map<String, dynamic>.from(e)).toList();
    }
  throw Exception('Failed to fetch listings: ${res.statusCode}');
  }

  /// Create order. Optionally pass Firebase idToken for Authorization header.
  static Future<String> createOrder(Map<String, dynamic> payload, {String? idToken}) async {
  final uri = Uri.parse('$baseUrl/api/v1/orders/');
    final headers = {'Content-Type': 'application/json'};
    if (idToken != null && idToken.isNotEmpty) headers['Authorization'] = 'Bearer ' + idToken;
    final res = await http.post(uri, headers: headers, body: jsonEncode(payload));
    if (res.statusCode == 200 || res.statusCode == 201) {
      final body = jsonDecode(res.body);
      return body['id']?.toString() ?? '';
    }
  throw Exception('Failed to create order: ${res.statusCode} - ${res.body}');
  }
}
