import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use localhost for Web, and machine IP for mobile
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    return 'http://192.168.100.10:3000';
  }

  static Future<List<dynamic>> getResources({String? category}) async {
    try {
      String url = '$baseUrl/api/resources';
      if (category != null) url += '?category=$category';

      print('Calling URL: $url');

      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['resources'];
      } else {
        throw Exception('Failed to load resources');
      }
    } catch (e) {
      print('Error fetching resources: $e');
      throw Exception('Connection failed. Please check your server.');
    }
  }

  static Future<Map<String, dynamic>> getResourceById(int id) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/resources/$id'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load resource');
      }
    } catch (e) {
      print('Error fetching resource details: $e');
      throw Exception('Connection failed');
    }
  }

  static Future<Map<String, dynamic>> askChatbot(String question) async {
    try {
      print('Calling Chatbot URL: $baseUrl/api/chat');
      print('Question: $question');

      final response = await http.post(
        Uri.parse('$baseUrl/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'question': question}),
      ).timeout(const Duration(seconds: 35)); // Give chatbot more time

      print('Chatbot Status: ${response.statusCode}');
      print('Chatbot Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Chatbot failed to respond');
      }
    } catch (e) {
      print('Chatbot Error: $e');
      throw Exception('Chatbot is currently unavailable. Please try again.');
    }
  }
}