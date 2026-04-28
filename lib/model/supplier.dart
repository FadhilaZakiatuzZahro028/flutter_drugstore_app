class Supplier {
  final int idSupplier;
  final String namaSupplier;
  final String? email;
  final String? phone;
  final String? alamat;
  final String? createdAt;

  Supplier({
    required this.idSupplier,
    required this.namaSupplier,
    this.email,
    this.phone,
    this.alamat,
    this.createdAt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      idSupplier: int.tryParse(json['id_supplier'].toString()) ?? 0,
      namaSupplier: json['nama_supplier']?.toString() ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      alamat: json['alamat']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_supplier': idSupplier,
      'nama_supplier': namaSupplier,
      'email': email,
      'phone': phone,
      'alamat': alamat,
      'created_at': createdAt,
    };
  }

  String get displayName => '$namaSupplier (ID: $idSupplier)';

  @override
  String toString() {
    return namaSupplier;
  }
}
