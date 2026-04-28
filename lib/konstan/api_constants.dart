class ApiConstants {
  static const String baseUrl = "http://10.165.174.171/server_mobile";

  // Auth Endpoints
  static const String login = '$baseUrl/auth/login.php';
  static const String logout = '$baseUrl/auth/logout.php';

  static const String dashboard = '$baseUrl/home.php';

  // Barang Endpoints
  static const String barangList = '$baseUrl/barang/index.php';
  static const String barangDetail = '$baseUrl/barang/index.php?id=';
  static const String createBarang = '$baseUrl/barang/create.php';
  static const String updateBarang = '$baseUrl/barang/update.php';
  static const String deleteBarang = '$baseUrl/barang/index.php';

  // Batch Endpoints
  static const String batchList = '$baseUrl/batch/index.php';
  static const String createBatch = '$baseUrl/batch/create.php';
  static const String updateBatch = '$baseUrl/batch/update.php';

  // Suppliers Endpoints
  static const String suppliersList = '$baseUrl/supplier/index.php';
  static const String createSupplier = '$baseUrl/supplier/create.php';
  static const String updateSupplier = '$baseUrl/supplier/update.php';

  // Transaksi Endpoints
  static const String transaksiList = '$baseUrl/transaksi/index.php';
  static const String createTransaksi = '$baseUrl/transaksi/create.php';
  static const String laporanTransaksi = '$baseUrl/transaksi/laporan.php';

  // Rekomendasi Endpoints
  static const String rekomendasiList = '$baseUrl/rekomendasi/index.php';
  static const String updateRekomendasi = '$baseUrl/rekomendasi/update.php';
  static const String dashboardRekomendasi =
      '$baseUrl/rekomendasi/dashboard.php';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Timeout
  static const Duration timeout = Duration(seconds: 30);
}
