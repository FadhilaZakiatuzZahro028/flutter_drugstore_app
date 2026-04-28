import 'package:flutter/material.dart';

class Rekomendasi {
  final int idRekomendasi;
  final int idBarang;
  final String jenisRekomendasi;
  final String alasan;
  final String status;
  final DateTime createdAt;
  final String namaBarang;
  final String kategori;
  final int totalStok;
  final int stokMinimum;
  final String namaSupplier;

  Rekomendasi({
    required this.idRekomendasi,
    required this.idBarang,
    required this.jenisRekomendasi,
    required this.alasan,
    required this.status,
    required this.createdAt,
    required this.namaBarang,
    required this.kategori,
    required this.totalStok,
    required this.stokMinimum,
    required this.namaSupplier,
  });

  factory Rekomendasi.fromJson(Map<String, dynamic> json) {
    int _parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        if (value.isEmpty) return 0;
        return int.tryParse(value) ?? 0;
      }
      if (value is double) return value.toInt();
      return 0;
    }

    String _parseString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    }

    DateTime _parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          try {
            return DateTime.parse(value.replaceAll(' ', 'T') + 'Z');
          } catch (e) {
            return DateTime.now();
          }
        }
      }
      return DateTime.now();
    }

    return Rekomendasi(
      idRekomendasi: _parseInt(json['id_rekomendasi']),
      idBarang: _parseInt(json['id_barang']),
      jenisRekomendasi: _parseString(json['jenis_rekomendasi']),
      alasan: _parseString(json['alasan']),
      status: _parseString(json['status']),
      createdAt: _parseDate(json['created_at']),
      namaBarang: _parseString(json['nama_barang']),
      kategori: _parseString(json['kategori']),
      totalStok: _parseInt(json['total_stok']),
      stokMinimum: _parseInt(json['stok_minimum']),
      namaSupplier: _parseString(json['nama_supplier']),
    );
  }

  Color get jenisColor {
    switch (jenisRekomendasi) {
      case 'RESTOCK':
        return Colors.blue;
      case 'WASPADA_EXPIRED':
        return Colors.orange;
      case 'SUDAH_EXPIRED':
        return Colors.red;
      case 'STOK_BERLEBIH':
        return Colors.purple;
      case 'STOK_HABIS':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  IconData get jenisIcon {
    switch (jenisRekomendasi) {
      case 'RESTOCK':
        return Icons.add_shopping_cart;
      case 'WASPADA_EXPIRED':
        return Icons.warning;
      case 'SUDAH_EXPIRED':
        return Icons.error;
      case 'STOK_BERLEBIH':
        return Icons.inventory_2;
      case 'STOK_HABIS':
        return Icons.remove_shopping_cart;
      default:
        return Icons.info;
    }
  }

  String get jenisLabel {
    switch (jenisRekomendasi) {
      case 'RESTOCK':
        return 'Restock';
      case 'WASPADA_EXPIRED':
        return 'Akan Expired';
      case 'SUDAH_EXPIRED':
        return 'Sudah Expired';
      case 'STOK_BERLEBIH':
        return 'Stok Berlebih';
      case 'STOK_HABIS':
        return 'Stok Habis';
      default:
        return jenisRekomendasi;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'AKTIF':
        return Colors.green;
      case 'DITINJAU':
        return Colors.orange;
      case 'DITERAPKAN':
        return Colors.blue;
      case 'DIBATALKAN':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'AKTIF':
        return Icons.check_circle;
      case 'DITINJAU':
        return Icons.remove_red_eye;
      case 'DITERAPKAN':
        return Icons.done_all;
      case 'DIBATALKAN':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'AKTIF':
        return 'Aktif';
      case 'DITINJAU':
        return 'Ditinjau';
      case 'DITERAPKAN':
        return 'Diterapkan';
      case 'DIBATALKAN':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  int get priority {
    switch (jenisRekomendasi) {
      case 'SUDAH_EXPIRED':
        return 1;
      case 'STOK_HABIS':
        return 2;
      case 'WASPADA_EXPIRED':
        return 3;
      case 'RESTOCK':
        return 4;
      case 'STOK_BERLEBIH':
        return 5;
      default:
        return 6;
    }
  }

  bool get isUrgent {
    return jenisRekomendasi == 'SUDAH_EXPIRED' ||
        jenisRekomendasi == 'STOK_HABIS' ||
        jenisRekomendasi == 'WASPADA_EXPIRED';
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  String get stokInfo {
    return '$totalStok / $stokMinimum';
  }

  bool get isStokRendah {
    return totalStok < stokMinimum;
  }

  // Konversi ke Map
  Map<String, dynamic> toJson() {
    return {
      'id_rekomendasi': idRekomendasi,
      'id_barang': idBarang,
      'jenis_rekomendasi': jenisRekomendasi,
      'alasan': alasan,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'nama_barang': namaBarang,
      'kategori': kategori,
      'total_stok': totalStok,
      'stok_minimum': stokMinimum,
      'nama_supplier': namaSupplier,
    };
  }

  @override
  String toString() {
    return 'Rekomendasi{id: $idRekomendasi, jenis: $jenisRekomendasi, barang: $namaBarang, status: $status}';
  }
}
