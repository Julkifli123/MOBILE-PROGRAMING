import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://jsonplaceholder.typicode.com';

  Future<List<Map<String, dynamic>>> getTodos() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/todos?_limit=10'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      throw Exception('Gagal mengambil data dari server.');
    } catch (e) {
      throw Exception('Tidak dapat mengambil data. Periksa koneksi internet.');
    }
  }

  Future<bool> addTodo({
    required String title,
    required bool completed,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/todos'),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'title': title,
              'completed': completed,
              'userId': 1,
            }),
          )
          .timeout(const Duration(seconds: 15));

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
