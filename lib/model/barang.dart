class Barang {
  final int idBarang;
  final int idSupplier;
  final String namaBarang;
  final String kategori;
  final int totalStok;
  final int stokMinimum;
  final int returnAllowed;
  final String statusBarang;
  final String createdAt;
  final String namaSupplier;

  Barang({
    required this.idBarang,
    required this.idSupplier,
    required this.namaBarang,
    required this.kategori,
    required this.totalStok,
    required this.stokMinimum,
    required this.returnAllowed,
    required this.statusBarang,
    required this.createdAt,
    required this.namaSupplier,
  });

  factory Barang.fromJson(Map<String, dynamic> json) {
    return Barang(
      idBarang: int.tryParse(json['id_barang'].toString()) ?? 0,
      idSupplier: int.tryParse(json['id_supplier'].toString()) ?? 0,
      namaBarang: json['nama_barang']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      totalStok: int.tryParse(json['total_stok'].toString()) ?? 0,
      stokMinimum: int.tryParse(json['stok_minimum'].toString()) ?? 0,
      returnAllowed:
          int.tryParse(json['retur_allowed']?.toString() ?? '1') ?? 1,
      statusBarang: json['status_barang']?.toString() ?? 'Active',
      createdAt: json['created_at']?.toString() ?? '',
      namaSupplier: json['nama_supplier']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_barang': idBarang,
      'id_supplier': idSupplier,
      'nama_barang': namaBarang,
      'kategori': kategori,
      'total_stok': totalStok,
      'stok_minimum': stokMinimum,
      'retur_allowed': returnAllowed,
      'status_barang': statusBarang,
      'created_at': createdAt,
      'nama_supplier': namaSupplier,
    };
  }
}
