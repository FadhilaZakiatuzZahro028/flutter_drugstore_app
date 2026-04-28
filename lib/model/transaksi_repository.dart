import '../model/transaksi.dart';
import '../konstan/api_service.dart';

class TransaksiRepository {
  final ApiService _apiService = ApiService();

  final String _baseUrl = 'http://10.0.2.2/server_mobile/transaksi';
  final String _apiBaseUrl = 'http://10.0.2.2/server_mobile';

  int _safeToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  String _safeToString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  // GET semua transaksi
  Future<List<Transaksi>> getTransaksi({String? jenis}) async {
    try {
      print(' Mengambil data transaksi...');
      String url = '$_baseUrl/index.php';

      if (jenis != null && jenis != 'SEMUA') {
        url = '${_baseUrl}/index.php?jenis=$jenis';
      }

      print(' Transaksi URL: $url');
      final response = await _apiService.get(url);

      print(' Transaksi response type: ${response.runtimeType}');

      if (response is List) {
        print(' Jumlah transaksi: ${response.length}');
        if (response.isNotEmpty) {
          print(' Contoh data transaksi pertama: ${response.first}');
        }
      }

      List<Transaksi> transaksiList = [];

      if (response is List) {
        for (var item in response) {
          try {
            // Konversi Map<dynamic
            Map<String, dynamic> jsonItem = {};
            item.forEach((key, value) {
              jsonItem[key.toString()] = value;
            });

            final transaksi = Transaksi.fromJson(jsonItem);
            transaksiList.add(transaksi);
          } catch (e) {
            print('Error parsing item: $e');
            print(' Item data: $item');
          }
        }
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('data') && response['data'] is List) {
          for (var item in response['data'] as List) {
            try {
              Map<String, dynamic> jsonItem = {};
              if (item is Map) {
                item.forEach((key, value) {
                  jsonItem[key.toString()] = value;
                });
              }

              final transaksi = Transaksi.fromJson(jsonItem);
              transaksiList.add(transaksi);
            } catch (e) {
              print(' Error parsing data item: $e');
            }
          }
        } else {
          print(' Response tidak memiliki key "data" atau bukan List');
        }
      } else if (response is Map<dynamic, dynamic>) {
        // Handle Map<dynamic, dynamic>
        final converted = response.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );

        if (converted.containsKey('data') && converted['data'] is List) {
          for (var item in converted['data'] as List) {
            try {
              Map<String, dynamic> jsonItem = {};
              if (item is Map) {
                item.forEach((key, value) {
                  jsonItem[key.toString()] = value;
                });
              }

              final transaksi = Transaksi.fromJson(jsonItem);
              transaksiList.add(transaksi);
            } catch (e) {
              print(' Error parsing converted item: $e');
            }
          }
        }
      }

      print(' Transaksi berhasil diparsing: ${transaksiList.length} items');
      return transaksiList;
    } catch (e) {
      print(' Error di getTransaksi: $e');
      throw Exception('Gagal mengambil transaksi: $e');
    }
  }

  // CREATE
  Future<Map<String, dynamic>> createTransaksi({
    required int idBarang,
    required int idBatch,
    required int idUser,
    required String jenisTransaksi,
    required int jumlah,
    String? keterangan,
  }) async {
    try {
      final data = {
        'id_barang': idBarang,
        'id_batch': idBatch,
        'id_user': idUser,
        'jenis_transaksi': jenisTransaksi,
        'jumlah': jumlah,
        if (keterangan != null && keterangan.isNotEmpty)
          'keterangan': keterangan,
      };

      final url = '$_baseUrl/create.php';
      final response = await _apiService.post(url, data);

      return response;
    } catch (e) {
      throw Exception('Gagal membuat transaksi: $e');
    }
  }

  // DELETE
  Future<Map<String, dynamic>> deleteTransaksi(int idTransaksi) async {
    try {
      final url = '$_baseUrl/index.php';
      final response = await _apiService.delete(url, {
        'id_transaksi': idTransaksi,
      });

      return response;
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }

  // GET laporan
  Future<Map<String, dynamic>> getLaporan({
    required String startDate,
    required String endDate,
    int? idBarang,
  }) async {
    try {
      String url =
          '$_baseUrl/laporan.php?start_date=$startDate&end_date=$endDate';
      if (idBarang != null && idBarang > 0) {
        url += '&id_barang=$idBarang';
      }

      final response = await _apiService.get(url);

      if (response is Map<String, dynamic>) {
        return response;
      } else if (response is Map<dynamic, dynamic>) {
        return response.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
      } else if (response is List) {
        return {
          'data': response,
          'periode': {'start_date': startDate, 'end_date': endDate},
        };
      } else {
        return {
          'data': response,
          'periode': {'start_date': startDate, 'end_date': endDate},
        };
      }
    } catch (e) {
      throw Exception('Gagal mengambil laporan: $e');
    }
  }

  // GET by ID
  Future<Transaksi?> getTransaksiById(int id) async {
    try {
      final url = '$_baseUrl/index.php?id=$id';
      final response = await _apiService.get(url);

      if (response is Map<String, dynamic>) {
        return Transaksi.fromJson(response);
      } else if (response is Map<dynamic, dynamic>) {
        final converted = response.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
        return Transaksi.fromJson(converted);
      }

      return null;
    } catch (e) {
      throw Exception('Gagal mengambil detail transaksi: $e');
    }
  }

  // GET semua barang untuk dropdown
  Future<List<Map<String, dynamic>>> getBarangList() async {
    try {
      print(' Mengakses API barang...');
      final url = '$_apiBaseUrl/barang/index.php';
      final response = await _apiService.get(url);

      print(' Barang response type: ${response.runtimeType}');

      List<Map<String, dynamic>> barangList = [];

      if (response is List) {
        print(' Barang data diterima sebagai List (${response.length} items)');
        for (var item in response) {
          barangList.add({
            'id': _safeToInt(item['id_barang'] ?? item['id']),
            'nama': _safeToString(item['nama_barang'] ?? item['nama']),
            'stok': _safeToInt(item['total_stok'] ?? item['stok'] ?? 0),
            'kategori': _safeToString(item['kategori']),
          });
        }
      } else if (response is Map<String, dynamic>) {
        print(' Barang data diterima sebagai Map');
        if (response.containsKey('data') && response['data'] is List) {
          final dataList = response['data'] as List;
          print(' Data list length: ${dataList.length}');
          for (var item in dataList) {
            barangList.add({
              'id': _safeToInt(item['id_barang'] ?? item['id']),
              'nama': _safeToString(item['nama_barang'] ?? item['nama']),
              'stok': _safeToInt(item['total_stok'] ?? item['stok'] ?? 0),
              'kategori': _safeToString(item['kategori']),
            });
          }
        } else {
          print(' Barang response Map tidak memiliki key "data"');
        }
      }

      print(' Barang list diproses: ${barangList.length} items');
      return barangList;
    } catch (e) {
      print(' Error di getBarangList: $e');
      throw Exception('Gagal mengambil data barang: $e');
    }
  }

  // GET  filter by id_barang
  Future<List<Map<String, dynamic>>> getBatchList({int? idBarang}) async {
    try {
      print(' Mengakses API batch...');
      String url = '$_apiBaseUrl/batch/index.php';
      if (idBarang != null) {
        url += '?id_barang=$idBarang';
      }

      print(' Batch URL: $url');
      final response = await _apiService.get(url);

      print(' Batch response type: ${response.runtimeType}');

      List<Map<String, dynamic>> batchList = [];

      if (response is List) {
        print(' Batch data diterima sebagai List (${response.length} items)');
        for (var item in response) {
          batchList.add({
            'id': _safeToInt(item['id_batch'] ?? item['id']),
            'kode': _safeToString(item['kode_batch'] ?? item['kode']),
            'stok': _safeToInt(item['sisa_stok'] ?? item['stok'] ?? 0),
            'id_barang': _safeToInt(item['id_barang']),
            'expired_date': _safeToString(item['expired_date']),
          });
        }
      } else if (response is Map<String, dynamic>) {
        print(' Batch data diterima sebagai Map');
        if (response.containsKey('data') && response['data'] is List) {
          for (var item in response['data'] as List) {
            batchList.add({
              'id': _safeToInt(item['id_batch'] ?? item['id']),
              'kode': _safeToString(item['kode_batch'] ?? item['kode']),
              'stok': _safeToInt(item['sisa_stok'] ?? item['stok'] ?? 0),
              'id_barang': _safeToInt(item['id_barang']),
              'expired_date': _safeToString(item['expired_date']),
            });
          }
        }
      }

      print(' Batch list diproses: ${batchList.length} items');
      return batchList;
    } catch (e) {
      print(' Error di getBatchList: $e');
      throw Exception('Gagal mengambil data batch: $e');
    }
  }

  // GET semua user untuk dropdown
  Future<List<Map<String, dynamic>>> getUserList() async {
    try {
      print(' Mengakses API user...');
      final url = '$_apiBaseUrl/users.php';
      final response = await _apiService.get(url);

      print(' User response type: ${response.runtimeType}');
      if (response is List) {
        print(' User list length: ${response.length}');
        if (response.isNotEmpty) {
          print(' First user item: ${response.first}');
        }
      }

      List<Map<String, dynamic>> userList = [];

      if (response is List) {
        for (var item in response) {
          userList.add({
            'id': _safeToInt(item['id_user'] ?? item['id']),
            'nama': _safeToString(
              item['username'] ?? item['nama'] ?? item['name'],
            ),
            'username': _safeToString(item['username']),
            'role': _safeToString(item['role'] ?? 'user'),
            'email': _safeToString(item['email'] ?? ''),
          });
        }
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('data') && response['data'] is List) {
          for (var item in response['data'] as List) {
            userList.add({
              'id': _safeToInt(item['id_user'] ?? item['id']),
              'nama': _safeToString(
                item['username'] ?? item['nama'] ?? item['name'],
              ),
              'username': _safeToString(item['username']),
              'role': _safeToString(item['role'] ?? 'user'),
              'email': _safeToString(item['email'] ?? ''),
            });
          }
        } else if (response.containsKey('status') &&
            response['status'] == false) {
          throw Exception(response['message'] ?? 'Gagal mengambil user');
        }
      }

      print(' User list diproses: ${userList.length} items');
      return userList;
    } catch (e) {
      print(' Error di getUserList: $e');

      // Return data default jika API error
      print(' Menggunakan data user default');
      return [
        {'id': 1, 'nama': 'Admin', 'username': 'admin', 'role': 'admin'},
        {'id': 2, 'nama': 'User', 'username': 'user', 'role': 'user'},
      ];
    }
  }

  // GET stok batch untuk validasi
  Future<int> getStokBatch(int idBatch) async {
    try {
      final url = '$_apiBaseUrl/batch/index.php?id=$idBatch';
      final response = await _apiService.get(url);

      if (response is Map<String, dynamic>) {
        return _safeToInt(response['sisa_stok'] ?? response['stok'] ?? 0);
      } else if (response is List && response.isNotEmpty) {
        final batch = response.first;
        return _safeToInt(batch['sisa_stok'] ?? batch['stok'] ?? 0);
      }

      return 0;
    } catch (e) {
      throw Exception('Gagal mengambil stok batch: $e');
    }
  }

  Future<int> getStokBarang(int idBarang) async {
    try {
      final url = '$_apiBaseUrl/barang/index.php?id=$idBarang';
      final response = await _apiService.get(url);

      if (response is Map<String, dynamic>) {
        return _safeToInt(response['total_stok'] ?? response['stok'] ?? 0);
      } else if (response is List && response.isNotEmpty) {
        final barang = response.first;
        return _safeToInt(barang['total_stok'] ?? barang['stok'] ?? 0);
      }

      return 0;
    } catch (e) {
      throw Exception('Gagal mengambil stok barang: $e');
    }
  }

  Future<void> testAllEndpoints() async {
    print(' TESTING ALL API ENDPOINTS ');

    try {
      // Test users
      print('\n1. Testing users endpoint...');
      final users = await getUserList();
      print(' Users: ${users.length} items');

      // Test barang
      print('\n2. Testing barang endpoint...');
      final barang = await getBarangList();
      print(' Barang: ${barang.length} items');

      // Test batch
      print('\n3. Testing batch endpoint...');
      final batch = await getBatchList();
      print(' Batch: ${batch.length} items');

      print('\n ALL TESTS PASSED!');
    } catch (e) {
      print('\n TEST FAILED: $e');
    }
  }
}
