import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Backend server address. Defaults to the backend running on this computer.
  /// To use the app from another device (e.g. a phone on the same Wi-Fi), run with
  /// `flutter run --dart-define=API_BASE_URL=http://YOUR-COMPUTER-IP:5000`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000',
  );

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  /* ------------------------------------------------------------
   * LOGGING ROUTES
   * ------------------------------------------------------------ */

  /// POST /api/logging
  static Future<Map<String, dynamic>> login(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/logging'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email}),
    );

    return jsonDecode(response.body);
  }

  /* ------------------------------------------------------------
   * INQUIRY ROUTES
   * ------------------------------------------------------------ */

  /// POST /api/inquiries
  static Future<Map<String, dynamic>> sendInquiry(
    String email,
    String inquiryText,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/inquiries'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'email': email,
        'inquiryText': inquiryText,
      }),
    );

    return jsonDecode(response.body);
  }

  /// GET /api/inquiries/:email
  static Future<Map<String, dynamic>> getInquiryHistory(String email) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/inquiries/${Uri.encodeComponent(email)}'),
    );

    return jsonDecode(response.body);
  }

  /* ------------------------------------------------------------
   * DEPARTMENTS ROUTES
   * ------------------------------------------------------------ */

  /// GET /api/departments
  static Future<Map<String, dynamic>> getDepartments() async {
    final response = await http.get(Uri.parse('$baseUrl/api/departments'));
    return jsonDecode(response.body);
  }

  /* ------------------------------------------------------------
   * KNOWLEDGE BASE ROUTES
   * ------------------------------------------------------------ */

  /// GET /api/knowledgebase
  static Future<Map<String, dynamic>> getKnowledgeBase() async {
    final response = await http.get(Uri.parse('$baseUrl/api/knowledgebase'));
    return jsonDecode(response.body);
  }

  /* ------------------------------------------------------------
   * FEEDBACK ROUTES
   * ------------------------------------------------------------ */

  /// POST /api/feedback
  static Future<Map<String, dynamic>> submitFeedback(
    String email,
    String inquiryId,
    int rating,
    String comment,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/feedback'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'email': email,
        'inquiryId': inquiryId,
        'rating': rating,
        'comment': comment,
      }),
    );

    return jsonDecode(response.body);
  }
}
