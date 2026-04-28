import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // GET
  Future<dynamic> get(String url) async {
    final response = await http.get(Uri.parse(url));

    // CEK ERROR
    final parsed = jsonDecode(response.body);

    if (parsed is Map) {
      return parsed['data'] ?? [];
    }

    return parsed;
  }

  // POST
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: ApiConstants.headers,
            body: jsonEncode(data),
          )
          .timeout(ApiConstants.timeout);

      return _parseResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: ${e.toString()}'};
    }
  }

  // PUT
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse(endpoint),
            headers: ApiConstants.headers,
            body: jsonEncode(data),
          )
          .timeout(ApiConstants.timeout);

      return _parseResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: ${e.toString()}'};
    }
  }

  //  DELETE
  Future<Map<String, dynamic>> delete(
    String endpoint,
    Map<String, dynamic>? data,
  ) async {
    try {
      final response = await http
          .delete(
            Uri.parse(endpoint),
            headers: ApiConstants.headers,
            body: data != null ? jsonEncode(data) : null,
          )
          .timeout(ApiConstants.timeout);

      return _parseResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: ${e.toString()}'};
    }
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    try {
      final dynamic decodedData = jsonDecode(response.body);

      Map<String, dynamic> data;
      if (decodedData is List) {
        data = {
          'status': true,
          'message': 'Success (List data)',
          'data': decodedData,
        };
      } else {
        data = decodedData as Map<String, dynamic>;
      }

      // UNTUK BATCH CREATE RESPONSE
      if (data.containsKey('id_batch') || data.containsKey('success')) {
        return {
          'status': data['status'] ?? data['success'] ?? false,
          'message': data['message']?.toString() ?? 'No message',
          'data': data,
          'id_batch': data['id_batch'],
        };
      }

      // UNTUK RESPONSE BIASA
      return {
        'status': data['status'] ?? false,
        'message': data['message'] ?? 'No message',
        'data': data['data'] ?? data,
      };
    } catch (e) {
      return {
        'status': false,
        'message': 'Format response tidak valid: ${e.toString()}',
        'error': e.toString(),
      };
    }
  }
}
