import 'package:projectuas2/model/home.dart';

import '../konstan/api_service.dart';

class HomeRepository {
  final ApiService _apiService = ApiService();

  final String _baseUrl = 'http://10.0.2.2/server_mobile';

  Future<HomeStats> getHomeStats() async {
    try {
      print(' Mengambil statistik home...');

      final url = '$_baseUrl/home.php';
      final response = await _apiService.get(url);

      if (response is Map<String, dynamic> && response['success'] == true) {
        return HomeStats.fromJson(response['data']);
      }

      // Fallback ke data demo
      return HomeStats(
        totalBarang: 24,
        totalBatch: 48,
        totalTransaksiHariIni: 12,
        totalStokKritis: 5,
        totalAkanExpired: 3,
        totalRekomendasiAktif: 7,
        totalNilaiStok: 12500000,
      );
    } catch (e) {
      print(' Error di getHomeStats: $e');
      // Return data demo jika error
      return HomeStats(
        totalBarang: 24,
        totalBatch: 48,
        totalTransaksiHariIni: 12,
        totalStokKritis: 5,
        totalAkanExpired: 3,
        totalRekomendasiAktif: 7,
        totalNilaiStok: 12500000,
      );
    }
  }

  Future<List<Map<String, dynamic>>> getRecentTransaksi() async {
    try {
      final url = '$_baseUrl/transaksi/index.php?limit=5';
      final response = await _apiService.get(url);

      List<Map<String, dynamic>> transaksiList = [];

      if (response is List) {
        for (var item in response) {
          Map<String, dynamic> jsonItem = {};
          if (item is Map) {
            item.forEach((key, value) {
              jsonItem[key.toString()] = value;
            });
          }
          transaksiList.add(jsonItem);
        }
      }

      return transaksiList.take(5).toList(); // Ambil 5 terbaru
    } catch (e) {
      print('❌ Error di getRecentTransaksi: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getStokKritis() async {
    try {
      final url = '$_baseUrl/barang/index.php';
      final response = await _apiService.get(url);

      List<Map<String, dynamic>> barangList = [];

      if (response is List) {
        for (var item in response) {
          Map<String, dynamic> jsonItem = {};
          if (item is Map) {
            item.forEach((key, value) {
              jsonItem[key.toString()] = value;
            });

            // Filter stok kritis (stok < minimum)
            final stok =
                int.tryParse(jsonItem['total_stok']?.toString() ?? '0') ?? 0;
            final stokMin =
                int.tryParse(jsonItem['stok_minimum']?.toString() ?? '0') ?? 0;

            if (stok < stokMin && stok > 0) {
              barangList.add(jsonItem);
            }
          }
        }
      }

      return barangList.take(5).toList(); // Ambil 5 teratas
    } catch (e) {
      print(' Error di getStokKritis: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getBatchAkanExpired() async {
    try {
      final url = '$_baseUrl/batch/index.php';
      final response = await _apiService.get(url);

      List<Map<String, dynamic>> batchList = [];

      if (response is List) {
        for (var item in response) {
          Map<String, dynamic> jsonItem = {};
          if (item is Map) {
            item.forEach((key, value) {
              jsonItem[key.toString()] = value;
            });

            // Filter
            final expiredDate = jsonItem['expired_date']?.toString() ?? '';
            if (expiredDate.isNotEmpty) {
              try {
                final expired = DateTime.parse(expiredDate);
                final now = DateTime.now();
                final diff = expired.difference(now).inDays;

                if (diff <= 30 && diff >= 0) {
                  batchList.add({...jsonItem, 'hari_menuju_expired': diff});
                }
              } catch (e) {}
            }
          }
        }
      }

      return batchList.take(5).toList(); // Ambil 5 teratas
    } catch (e) {
      print(' Error di getBatchAkanExpired: $e');
      return [];
    }
  }
}
