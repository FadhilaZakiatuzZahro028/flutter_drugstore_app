class HomeStats {
  final int totalBarang;
  final int totalBatch;
  final int totalTransaksiHariIni;
  final int totalStokKritis;
  final int totalAkanExpired;
  final int totalRekomendasiAktif;
  final double totalNilaiStok;

  HomeStats({
    required this.totalBarang,
    required this.totalBatch,
    required this.totalTransaksiHariIni,
    required this.totalStokKritis,
    required this.totalAkanExpired,
    required this.totalRekomendasiAktif,
    required this.totalNilaiStok,
  });

  factory HomeStats.empty() {
    return HomeStats(
      totalBarang: 0,
      totalBatch: 0,
      totalTransaksiHariIni: 0,
      totalStokKritis: 0,
      totalAkanExpired: 0,
      totalRekomendasiAktif: 0,
      totalNilaiStok: 0,
    );
  }

  factory HomeStats.fromJson(Map<String, dynamic> json) {
    return HomeStats(
      totalBarang: json['total_barang'] ?? 0,
      totalBatch: json['total_batch'] ?? 0,
      totalTransaksiHariIni: json['transaksi_hari_ini'] ?? 0,
      totalStokKritis: json['stok_kritis'] ?? 0,
      totalAkanExpired: json['akan_expired'] ?? 0,
      totalRekomendasiAktif: json['rekomendasi_aktif'] ?? 0,
      totalNilaiStok: (json['total_nilai_stok'] ?? 0).toDouble(),
    );
  }
}
