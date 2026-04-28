import 'package:flutter/material.dart';
import 'package:projectuas2/konstan/api_constants.dart';
import 'package:projectuas2/konstan/api_service.dart';
import 'package:projectuas2/model/barang.dart';
import 'package:projectuas2/model/supplier.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class CreateBarangPage extends StatefulWidget {
  const CreateBarangPage({super.key});

  @override
  State<CreateBarangPage> createState() => _CreateBarangPageState();
}

class _CreateBarangPageState extends State<CreateBarangPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _isLoadingSuppliers = true;
  String _supplierError = '';

  // SU DROP
  List<Supplier> _suppliers = [];
  Supplier? _selectedSupplier;

  // Controller
  final _namaController = TextEditingController();
  final _kategoriController = TextEditingController();
  final _stokMinimumController = TextEditingController(text: '10');
  final _totalStokController = TextEditingController(text: '0');

  // VALUES
  int _returnAllowed = 1;
  String _statusBarang = 'Active';

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() {
      _isLoadingSuppliers = true;
      _supplierError = '';
    });

    try {
      final response = await _apiService.get(ApiConstants.suppliersList);

      debugPrint('Supplier Response Type: ${response.runtimeType}');
      debugPrint('Supplier Data: $response');

      if (response is List) {
        final List<Supplier> supplierList = response
            .whereType<Map<String, dynamic>>()
            .map((item) => Supplier.fromJson(item))
            .where((supplier) => supplier.idSupplier > 0)
            .toList();

        setState(() {
          _suppliers = supplierList;
          _isLoadingSuppliers = false;

          if (supplierList.isNotEmpty) {
            _selectedSupplier = supplierList.first;
          }
        });
      } else if (response is Map && response['error'] != null) {
        setState(() {
          _supplierError = response['error'].toString();
          _isLoadingSuppliers = false;
        });
      } else {
        setState(() {
          _supplierError = 'Gagal memuat data supplier';
          _isLoadingSuppliers = false;
        });
      }
    } catch (e) {
      setState(() {
        _supplierError = 'Error: ${e.toString()}';
        _isLoadingSuppliers = false;
      });
    }
  }

  Future<void> _saveBarang() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSupplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pilih supplier terlebih dahulu'),
          backgroundColor: WarnaAplikasi.danger,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final barang = Barang(
        idBarang: 0,
        idSupplier: _selectedSupplier!.idSupplier,
        namaBarang: _namaController.text,
        kategori: _kategoriController.text,
        totalStok: int.tryParse(_totalStokController.text) ?? 0,
        stokMinimum: int.tryParse(_stokMinimumController.text) ?? 10,
        returnAllowed: _returnAllowed,
        statusBarang: _statusBarang,
        createdAt: DateTime.now().toIso8601String(),
        namaSupplier: _selectedSupplier!.namaSupplier,
      );

      final response = await _apiService.post(
        ApiConstants.createBarang,
        barang.toJson(),
      );

      if ((response['success'] == true || response['status'] == 'success')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Barang berhasil ditambahkan',
            ),
            backgroundColor: WarnaAplikasi.success,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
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
            content: Text(
              response['message']?.toString() ?? 'Gagal menambahkan barang',
            ),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Barang Baru'),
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
                // Header Information
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: WarnaAplikasi.info),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Isi form berikut untuk menambahkan barang baru ke inventory.',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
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
                    hintText: 'Masukkan nama barang',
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
                    hintText: 'Contoh: Obat, Alat Kesehatan, dll',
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

                // Stok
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
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Supplier
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Supplier *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        if (_isLoadingSuppliers)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: WarnaAplikasi.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: _isLoadingSuppliers
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: WarnaAplikasi.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Memuat data supplier...',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : _supplierError.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: WarnaAplikasi.danger,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _supplierError,
                                      style: TextStyle(
                                        color: WarnaAplikasi.danger,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.refresh,
                                      color: WarnaAplikasi.primary,
                                    ),
                                    onPressed: _loadSuppliers,
                                  ),
                                ],
                              ),
                            )
                          : _suppliers.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Tidak ada supplier tersedia',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            )
                          : DropdownButtonHideUnderline(
                              child: DropdownButton<Supplier>(
                                value: _selectedSupplier,
                                isExpanded: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                icon: const Icon(Icons.arrow_drop_down),
                                hint: const Text('Pilih Supplier'),
                                items: _suppliers.map((Supplier supplier) {
                                  return DropdownMenuItem<Supplier>(
                                    value: supplier,
                                    child: Text(
                                      supplier.namaSupplier,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (Supplier? newValue) {
                                  setState(() {
                                    _selectedSupplier = newValue;
                                  });
                                },
                              ),
                            ),
                    ),
                    if (_selectedSupplier != null) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'Terpilih: ${_selectedSupplier!.namaSupplier} (ID: ${_selectedSupplier!.idSupplier})',
                          style: TextStyle(
                            fontSize: 12,
                            color: WarnaAplikasi.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Return Allowed',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _returnAllowed,
                          isExpanded: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          icon: const Icon(Icons.arrow_drop_down),
                          items: [
                            DropdownMenuItem(
                              value: 1,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: WarnaAplikasi.success,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Ya - Return diperbolehkan',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 0,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.cancel_outlined,
                                    color: WarnaAplikasi.danger,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Tidak - Return tidak diperbolehkan',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (int? newValue) {
                            setState(() {
                              _returnAllowed = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _statusBarang,
                          isExpanded: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          icon: const Icon(Icons.arrow_drop_down),
                          items: ['Active', 'Inactive']
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                              )
                              .toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _statusBarang = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _isLoading ? null : _saveBarang,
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
                          'Simpan Barang',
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
