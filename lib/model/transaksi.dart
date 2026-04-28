class Transaksi {
  final int idTransaksi;
  final int idBarang;
  final int idBatch;
  final int idUser;
  final String jenisTransaksi;
  final int jumlah;
  final DateTime tanggalTransaksi;
  final String? keterangan;
  final String namaBarang;
  final String kodeBatch;
  final String username;

  Transaksi({
    required this.idTransaksi,
    required this.idBarang,
    required this.idBatch,
    required this.idUser,
    required this.jenisTransaksi,
    required this.jumlah,
    required this.tanggalTransaksi,
    this.keterangan,
    required this.namaBarang,
    required this.kodeBatch,
    required this.username,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    try {
      int safeParseInt(dynamic value) {
        if (value == null) return 0;
        if (value is int) return value;
        if (value is String) {
          // Handle string kosong atau null
          if (value.isEmpty) return 0;
          return int.tryParse(value) ?? 0;
        }
        if (value is double) return value.toInt();
        return 0;
      }

      String safeParseString(dynamic value) {
        if (value == null) return '';
        if (value is String) return value;
        return value.toString();
      }

      DateTime safeParseDate(dynamic value) {
        if (value == null) return DateTime.now();
        if (value is DateTime) return value;
        if (value is String) {
          try {
            return DateTime.parse(value);
          } catch (e) {
            final timestamp = int.tryParse(value);
            if (timestamp != null) {
              return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
            }
            return DateTime.now();
          }
        }
        if (value is int) {
          return DateTime.fromMillisecondsSinceEpoch(value * 1000);
        }
        return DateTime.now();
      }

      return Transaksi(
        idTransaksi: safeParseInt(json['id_transaksi'] ?? json['id']),
        idBarang: safeParseInt(json['id_barang']),
        idBatch: safeParseInt(json['id_batch']),
        idUser: safeParseInt(json['id_user']),
        jenisTransaksi: safeParseString(
          json['jenis_transaksi'] ?? json['jenis'],
        ),
        jumlah: safeParseInt(json['jumlah']),
        tanggalTransaksi: safeParseDate(
          json['tanggal_transaksi'] ?? json['tanggal'] ?? json['created_at'],
        ),
        keterangan: json['keterangan']?.toString(),
        namaBarang: safeParseString(json['nama_barang'] ?? json['nama']),
        kodeBatch: safeParseString(json['kode_batch'] ?? json['kode']),
        username: safeParseString(json['username'] ?? json['user']),
      );
    } catch (e) {
      print('Error parsing Transaksi from JSON: $e');
      print(' JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => {
    'id_transaksi': idTransaksi,
    'id_barang': idBarang,
    'id_batch': idBatch,
    'id_user': idUser,
    'jenis_transaksi': jenisTransaksi,
    'jumlah': jumlah,
    'tanggal_transaksi': tanggalTransaksi.toIso8601String(),
    'keterangan': keterangan,
    'nama_barang': namaBarang,
    'kode_batch': kodeBatch,
    'username': username,
  };
}
