class Batch {
  int idBatch;
  int idBarang;
  String kodeBatch;
  String expiredDate;
  int stokBatch;
  String? createdAt;
  int? sisaStok;
  String? tglExpired;
  String? namaBarang;
  String? kategori;

  Batch({
    required this.idBatch,
    required this.idBarang,
    required this.kodeBatch,
    required this.expiredDate,
    required this.stokBatch,
    this.createdAt,
    this.sisaStok,
    this.tglExpired,
    this.namaBarang,
    this.kategori,
  });

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      idBatch: int.tryParse(json['id_batch'].toString()) ?? 0,
      idBarang: int.tryParse(json['id_barang'].toString()) ?? 0,
      kodeBatch: json['kode_batch']?.toString() ?? '',
      expiredDate: json['expired_date']?.toString() ?? '',
      stokBatch: int.tryParse(json['stok_batch'].toString()) ?? 0,
      createdAt: json['created_at']?.toString(),
      sisaStok: int.tryParse(json['sisa_stok']?.toString() ?? '0'),
      tglExpired: json['tgl_expired']?.toString(),
      namaBarang: json['nama_barang']?.toString(),
      kategori: json['kategori']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_batch': idBatch,
      'id_barang': idBarang,
      'kode_batch': kodeBatch,
      'expired_date': expiredDate,
      'stok_batch': stokBatch,
      'created_at': createdAt,
      'sisa_stok': sisaStok,
      'tgl_expired': tglExpired,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'id_barang': idBarang,
      'kode_batch': kodeBatch,
      'expired_date': expiredDate,
      'stok_batch': stokBatch,
      'sisa_stok': sisaStok ?? stokBatch,
      'tgl_expired': tglExpired ?? expiredDate,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'id_batch': idBatch,
      'id_barang': idBarang,
      'kode_batch': kodeBatch,
      'expired_date': expiredDate,
      'stok_batch': stokBatch,
      'sisa_stok': sisaStok ?? stokBatch,
      'tgl_expired': tglExpired ?? expiredDate,
    };
  }
}
