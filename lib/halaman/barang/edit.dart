import 'package:flutter/material.dart';
import 'package:projectuas2/konstan/api_constants.dart';
import 'package:projectuas2/konstan/api_service.dart';
import 'package:projectuas2/model/barang.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class EditBarangPage extends StatefulWidget {
  final Barang barang;

  const EditBarangPage({super.key, required this.barang});

  @override
  State<EditBarangPage> createState() => _EditBarangPageState();
}

class _EditBarangPageState extends State<EditBarangPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;

  // Controller
  late TextEditingController _namaController;
  late TextEditingController _kategoriController;
  late TextEditingController _stokMinimumController;
  late TextEditingController _totalStokController;
  late TextEditingController _supplierController;

  // Values
  late int _returnAllowed;
  late String _statusBarang;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.barang.namaBarang);
    _kategoriController = TextEditingController(text: widget.barang.kategori);
    _stokMinimumController = TextEditingController(
      text: widget.barang.stokMinimum.toString(),
    );
    _totalStokController = TextEditingController(
      text: widget.barang.totalStok.toString(),
    );
    _supplierController = TextEditingController(
      text: widget.barang.idSupplier.toString(),
    );
    _returnAllowed = widget.barang.returnAllowed;
    _statusBarang = widget.barang.statusBarang;
  }

  Future<void> _updateBarang() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final updatedBarang = Barang(
        idBarang: widget.barang.idBarang,
        idSupplier:
            int.tryParse(_supplierController.text) ?? widget.barang.idSupplier,
        namaBarang: _namaController.text,
        kategori: _kategoriController.text,
        totalStok:
            int.tryParse(_totalStokController.text) ?? widget.barang.totalStok,
        stokMinimum:
            int.tryParse(_stokMinimumController.text) ??
            widget.barang.stokMinimum,
        returnAllowed: _returnAllowed,
        statusBarang: _statusBarang,
        createdAt: widget.barang.createdAt,
        namaSupplier: widget.barang.namaSupplier,
      );

      final response = await _apiService.put(
        ApiConstants.updateBarang,
        updatedBarang.toJson(),
      );

      if ((response['success'] == true || response['status'] == 'success')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Barang berhasil diperbarui',
            ),
            backgroundColor: WarnaAplikasi.success,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
      } else if (response['warning'] != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['warning'].toString()),
            backgroundColor: WarnaAplikasi.warning,
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (response['error'] != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'].toString()),
            backgroundColor: WarnaAplikasi.danger,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Format response tidak valid'),
            backgroundColor: WarnaAplikasi.danger,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: WarnaAplikasi.danger,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kategoriController.dispose();
    _stokMinimumController.dispose();
    _totalStokController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Barang'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Informasi
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: WarnaAplikasi.info),
                            const SizedBox(width: 12),
                            const Text(
                              'Edit Barang',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ID: ${widget.barang.idBarang}',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        if (widget.barang.createdAt.isNotEmpty)
                          Text(
                            'Dibuat: ${widget.barang.createdAt.length >= 10 ? widget.barang.createdAt.substring(0, 10) : widget.barang.createdAt}',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Nama Barang
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Barang *',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama barang wajib diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Kategori
                TextFormField(
                  controller: _kategoriController,
                  decoration: const InputDecoration(
                    labelText: 'Kategori *',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Kategori wajib diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // INI BUAT STOK YA
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _totalStokController,
                        decoration: const InputDecoration(
                          labelText: 'Total Stok',
                          prefixIcon: Icon(Icons.numbers_outlined),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return null;
                          }
                          final val = int.tryParse(value);
                          if (val == null || val < 0) {
                            return 'Harus angka positif';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _stokMinimumController,
                        decoration: const InputDecoration(
                          labelText: 'Stok Minimum',
                          prefixIcon: Icon(Icons.warning_amber_outlined),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return null;
                          }
                          final val = int.tryParse(value);
                          if (val == null || val < 0) {
                            return 'Harus angka positif';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ID S
                TextFormField(
                  controller: _supplierController,
                  decoration: const InputDecoration(
                    labelText: 'ID Supplier *',
                    prefixIcon: Icon(Icons.business_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ID Supplier wajib diisi';
                    }
                    final id = int.tryParse(value);
                    if (id == null || id <= 0) {
                      return 'ID Supplier harus angka positif';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Return Allowed',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _returnAllowed,
                      isExpanded: true,
                      icon: const Icon(Icons.arrow_drop_down, size: 24),
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                      items: [
                        DropdownMenuItem(
                          value: 1,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                color: WarnaAplikasi.success,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              const Flexible(
                                child: Text(
                                  'Ya - Return diperbolehkan',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cancel_outlined,
                                color: WarnaAplikasi.danger,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              const Flexible(
                                child: Text(
                                  'Tidak - Return tidak diperbolehkan',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _returnAllowed = value!;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // STATUS
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _statusBarang,
                      isExpanded: true,
                      icon: const Icon(Icons.arrow_drop_down, size: 24),
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                      items: ['Active', 'Inactive']
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _statusBarang = value!;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // STATUS
                DropdownButtonFormField<String>(
                  initialValue: _statusBarang,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.circle_outlined),
                  ),
                  items: ['Active', 'Inactive']
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _statusBarang = value!;
                    });
                  },
                ),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _isLoading ? null : _updateBarang,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WarnaAplikasi.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Update Barang',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
