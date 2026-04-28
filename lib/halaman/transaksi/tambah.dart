import 'package:flutter/material.dart';
import 'package:projectuas2/model/transaksi_repository.dart';

class CreateTransaksiPage extends StatefulWidget {
  const CreateTransaksiPage({super.key});

  @override
  State<CreateTransaksiPage> createState() => _CreateTransaksiPageState();
}

class _CreateTransaksiPageState extends State<CreateTransaksiPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();
  final TransaksiRepository _repository = TransaksiRepository();

  String _selectedJenis = 'MASUK';
  int? _selectedBarangId;
  int? _selectedBatchId;
  int? _selectedUserId;
  bool _isLoading = false;
  bool _isLoadingData = true;

  // Data dari API
  List<Map<String, dynamic>> _barangList = [];
  List<Map<String, dynamic>> _batchList = [];
  List<Map<String, dynamic>> _userList = [];

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try {
      // Load data
      final [barangData, userData] = await Future.wait([
        _repository.getBarangList(),
        _repository.getUserList(),
      ]);

      setState(() {
        _barangList = barangData;
        _userList = userData;
        _isLoadingData = false;
      });

      if (_selectedBarangId != null) {
        await _loadBatchByBarang(_selectedBarangId!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal load data: ${e.toString()}')),
        );
        setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _loadBatchByBarang(int idBarang) async {
    try {
      setState(() => _isLoadingData = true);
      final batchData = await _repository.getBatchList(idBarang: idBarang);
      setState(() {
        _batchList = batchData;
        _isLoadingData = false;
        _selectedBatchId = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _repository.createTransaksi(
        idBarang: _selectedBarangId!,
        idBatch: _selectedBatchId!,
        idUser: _selectedUserId!,
        jenisTransaksi: _selectedJenis,
        jumlah: int.parse(_jumlahController.text),
        keterangan: _keteranganController.text.isEmpty
            ? null
            : _keteranganController.text,
      );

      if (result['status'] == true || result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Berhasil!')),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Gagal!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Transaksi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Jenis Transaksi
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Jenis Transaksi',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('MASUK'),
                                    value: 'MASUK',
                                    groupValue: _selectedJenis,
                                    onChanged: (value) =>
                                        setState(() => _selectedJenis = value!),
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('KELUAR'),
                                    value: 'KELUAR',
                                    groupValue: _selectedJenis,
                                    onChanged: (value) =>
                                        setState(() => _selectedJenis = value!),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Pilih Barang',
                        border: const OutlineInputBorder(),
                        suffixIcon: _barangList.isEmpty
                            ? const Icon(Icons.warning, color: Colors.orange)
                            : null,
                      ),
                      initialValue: _selectedBarangId,
                      items: _barangList.isEmpty
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text(
                                  'Tidak ada barang tersedia',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ]
                          : _barangList.map((barang) {
                              return DropdownMenuItem<int>(
                                value: barang['id'],
                                child: Text(
                                  '${barang['nama']} (Stok: ${barang['stok']})',
                                ),
                              );
                            }).toList(),
                      onChanged: (value) async {
                        if (value != null) {
                          setState(() => _selectedBarangId = value);
                          await _loadBatchByBarang(value);
                        }
                      },
                      validator: (value) {
                        if (value == null) return 'Pilih barang';
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Pilih Batch',
                        border: const OutlineInputBorder(),
                        suffixIcon: _selectedBarangId == null
                            ? const Icon(Icons.info, color: Colors.blue)
                            : _batchList.isEmpty
                            ? const Icon(Icons.warning, color: Colors.orange)
                            : null,
                      ),
                      initialValue: _selectedBatchId,
                      items: _selectedBarangId == null
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text(
                                  'Pilih barang terlebih dahulu',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ]
                          : _batchList.isEmpty
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text(
                                  'Tidak ada batch untuk barang ini',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ]
                          : _batchList.map((batch) {
                              return DropdownMenuItem<int>(
                                value: batch['id'],
                                child: Text(
                                  '${batch['kode']} (Stok: ${batch['stok']})',
                                ),
                              );
                            }).toList(),
                      onChanged: _selectedBarangId == null
                          ? null
                          : (value) {
                              setState(() => _selectedBatchId = value);
                            },
                      validator: (value) {
                        if (_selectedBarangId != null && value == null) {
                          return 'Pilih batch';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Pilih User',
                        border: const OutlineInputBorder(),
                        suffixIcon: _userList.isEmpty
                            ? const Icon(Icons.warning, color: Colors.orange)
                            : null,
                      ),
                      initialValue: _selectedUserId,
                      items: _userList.isEmpty
                          ? [
                              const DropdownMenuItem(
                                value: null,
                                child: Text(
                                  'Tidak ada user tersedia',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ]
                          : _userList.map((user) {
                              return DropdownMenuItem<int>(
                                value: user['id'],
                                child: Text(
                                  '${user['nama']} (${user['role']})',
                                ),
                              );
                            }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedUserId = value);
                      },
                      validator: (value) => value == null ? 'Pilih user' : null,
                    ),

                    const SizedBox(height: 16),

                    // Jumlah
                    TextFormField(
                      controller: _jumlahController,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Masukkan jumlah';
                        }
                        final jumlah = int.tryParse(value);
                        if (jumlah == null || jumlah <= 0) {
                          return 'Jumlah harus angka positif';
                        }

                        // Validasi stok jika transaksi KELUAR
                        if (_selectedJenis == 'KELUAR' &&
                            _selectedBatchId != null) {
                          final selectedBatch = _batchList.firstWhere(
                            (batch) => batch['id'] == _selectedBatchId,
                            orElse: () => {'stok': 0},
                          );
                          if (jumlah > (selectedBatch['stok'] ?? 0)) {
                            return 'Stok batch tidak mencukupi';
                          }
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _keteranganController,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan (opsional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed:
                            (_isLoading ||
                                _selectedBarangId == null ||
                                _selectedBatchId == null ||
                                _selectedUserId == null)
                            ? null
                            : _submitForm,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(
                          _isLoading ? 'Menyimpan...' : 'Simpan Transaksi',
                          style: const TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }
}
