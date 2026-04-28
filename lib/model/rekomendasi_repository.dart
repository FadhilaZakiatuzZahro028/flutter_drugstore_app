import '../konstan/api_service.dart';
import 'rekomendasi.dart';

class RekomendasiRepository {
  final ApiService _apiService = ApiService();

  final String _baseUrl = 'http://10.0.2.2/server_mobile/rekomendasi';

  int _safeToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      if (value.isEmpty) return 0;
      return int.tryParse(value) ?? 0;
    }
    if (value is double) return value.toInt();
    return 0;
  }

  String _safeToString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  Future<List<Rekomendasi>> getRekomendasi({
    String? status,
    String? jenis,
  }) async {
    try {
      print(' Mengambil data rekomendasi...');

      String url = '$_baseUrl/index.php';
      List<String> params = [];

      if (status != null && status.isNotEmpty) {
        params.add('status=$status');
      }
      if (jenis != null && jenis.isNotEmpty) {
        params.add('jenis=$jenis');
      }

      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      print(' Rekomendasi URL: $url');
      final response = await _apiService.get(url);

      List<Rekomendasi> rekomendasiList = [];

      if (response is List) {
        for (var item in response) {
          try {
            Map<String, dynamic> jsonItem = {};
            if (item is Map) {
              item.forEach((key, value) {
                jsonItem[key.toString()] = value;
              });
            }

            final rekomendasi = Rekomendasi.fromJson(jsonItem);
            rekomendasiList.add(rekomendasi);
          } catch (e) {
            print(' Error parsing rekomendasi item: $e');
          }
        }
      }

      print(' Rekomendasi loaded: ${rekomendasiList.length} items');
      return rekomendasiList;
    } catch (e) {
      print(' Error di getRekomendasi: $e');
      throw Exception('Gagal mengambil rekomendasi: $e');
    }
  }

  Future<Map<String, dynamic>> generateRekomendasi() async {
    try {
      print(' Generate rekomendasi...');
      final url = '$_baseUrl/index.php';

      final data = {'action': 'generate'};

      final response = await _apiService.post(url, data);
      print(' Generate response: $response');
      return response;
    } catch (e) {
      print(' Error di generateRekomendasi: $e');
      throw Exception('Gagal generate rekomendasi: $e');
    }
  }

  Future<Map<String, dynamic>> deleteRekomendasi(int idRekomendasi) async {
    try {
      final url = '$_baseUrl/index.php';
      final response = await _apiService.delete(url, {
        'id_rekomendasi': idRekomendasi,
      });

      return response;
    } catch (e) {
      throw Exception('Gagal menghapus rekomendasi: $e');
    }
  }

  Future<Rekomendasi?> getRekomendasiById(int id) async {
    try {
      final url = '$_baseUrl/index.php?id=$id';
      final response = await _apiService.get(url);

      if (response is Map<String, dynamic>) {
        return Rekomendasi.fromJson(response);
      } else if (response is Map<dynamic, dynamic>) {
        final converted = response.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
        return Rekomendasi.fromJson(converted);
      }

      return null;
    } catch (e) {
      throw Exception('Gagal mengambil detail rekomendasi: $e');
    }
  }

  Future<Map<String, dynamic>> updateStatus({
    required int idRekomendasi,
    required String status,
  }) async {
    try {
      final url = '$_baseUrl/update.php';
      final response = await _apiService.put(url, {
        'id_rekomendasi': idRekomendasi,
        'status': status,
      });

      print(' Status updated: $response');
      return response;
    } catch (e) {
      print(' Error update status: $e');
      throw Exception('Gagal update status rekomendasi: $e');
    }
  }

  // ignore: unused_element
  void _testHelperFunctions() {
    final testInt = _safeToInt('123');
    final testString = _safeToString(456);
    print('Test helpers - Int: $testInt, String: $testString');
  }
}
