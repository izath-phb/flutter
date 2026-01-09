import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.56.219:5000/api';

  // ==========================
  // LOGIN GOOGLE
  // ==========================
  static Future<Map<String, dynamic>> loginGoogle(String firebaseToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_token': firebaseToken}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Google login gagal: ${response.body}');
    }
  }

  // ==========================
  // REGISTER
  // ==========================
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Register gagal: ${response.body}');
    }
  }

  // ==========================
  // GET PROFILE
  // ==========================
  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal ambil data profile: ${response.body}');
    }
  }

  // ==========================
  // SUBMIT FEEDBACK
  // ==========================
  static Future<bool> submitFeedback({
    required String token,
    required int rating,
    required String feedbackType,
    required String comment,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/feedback'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "rating": rating,
        "feedback_type": feedbackType,
        "comment": comment,
      }),
    );

    return response.statusCode == 201;
  }

  // ==========================
  // GET RECOMMENDATION
  // ==========================
  static Future<Map<String, dynamic>> getRecommendation(
    String token,
    String bmi,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lifestyle/recommendation?bmi=$bmi'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal ambil rekomendasi: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> bodyDetection({
    required File image,
    required String name,
    required String gender,
    required int age,
    required double heightCm,
    required double weightKg,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    final uri = Uri.parse('$baseUrl/body-detection');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(await http.MultipartFile.fromPath('image', image.path));

    request.fields.addAll({
      'name': name,
      'gender': gender == 'Pria' ? 'male' : 'female',
      'age': age.toString(),
      'height_cm': heightCm.toString(),
      'weight_kg': weightKg.toString(),
    });

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(body));
    } else {
      throw Exception(body);
    }
  }

  // ==========================
  // CHATBOT
  // ==========================
  static Future<String> askChatbot({
    required String token,
    required String message,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chatbot/ask'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({"message": message}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['bot_reply'];
    } else {
      throw Exception('Chatbot error');
    }
  }
}
