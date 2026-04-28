import 'package:flutter/material.dart';
import 'package:projectuas2/konstan/api_constants.dart';
import 'package:projectuas2/konstan/api_service.dart';
import 'package:projectuas2/model/batch.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class EditBatchPage extends StatefulWidget {
  final Batch batch;

  const EditBatchPage({super.key, required this.batch});

  @override
  State<EditBatchPage> createState() => _EditBatchPageState();
}

class _EditBatchPageState extends State<EditBatchPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;

  // Controller
  late TextEditingController _idBarangController;
  late TextEditingController _kodeBatchController;
  late TextEditingController _expiredDateController;
  late TextEditingController _stokBatchController;
  late TextEditingController _sisaStokController;
  late TextEditingController _tglExpiredController;

  DateTime? _selectedExpiredDate;
  DateTime? _selectedTglExpired;

  @override
  void initState() {
    super.initState();
    _idBarangController = TextEditingController(
      text: widget.batch.idBarang.toString(),
    );
    _kodeBatchController = TextEditingController(text: widget.batch.kodeBatch);
    _expiredDateController = TextEditingController(
      text: widget.batch.expiredDate,
    );
    _stokBatchController = TextEditingController(
      text: widget.batch.stokBatch.toString(),
    );
    _sisaStokController = TextEditingController(
      text:
          widget.batch.sisaStok?.toString() ??
          widget.batch.stokBatch.toString(),
    );
    _tglExpiredController = TextEditingController(
      text: widget.batch.tglExpired ?? widget.batch.expiredDate,
    );

    if (widget.batch.expiredDate.isNotEmpty) {
      _selectedExpiredDate = DateTime.tryParse(widget.batch.expiredDate);
    }
    if (widget.batch.tglExpired != null &&
        widget.batch.tglExpired!.isNotEmpty) {
      _selectedTglExpired = DateTime.tryParse(widget.batch.tglExpired!);
    } else if (widget.batch.expiredDate.isNotEmpty) {
      _selectedTglExpired = DateTime.tryParse(widget.batch.expiredDate);
    }
  }

  Future<void> _selectExpiredDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiredDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedExpiredDate = picked;
        _expiredDateController.text = picked.toLocal().toString().split(' ')[0];
      });
    }
  }

  Future<void> _selectTglExpired(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedTglExpired ?? _selectedExpiredDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedTglExpired = picked;
        _tglExpiredController.text = picked.toLocal().toString().split(' ')[0];
      });
    }
  }

  Future<void> _updateBatch() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final updatedBatch = Batch(
        idBatch: widget.batch.idBatch,
        idBarang: int.tryParse(_idBarangController.text) ?? 0,
        kodeBatch: _kodeBatchController.text,
        expiredDate: _expiredDateController.text,
        stokBatch: int.tryParse(_stokBatchController.text) ?? 0,
        sisaStok: int.tryParse(_sisaStokController.text),
        tglExpired: _tglExpiredController.text,
      );

      final response = await _apiService.put(
        ApiConstants.batchList,
        updatedBatch.toUpdateJson(),
      );

      debugPrint('API Response: $response');

      final bool isSuccess =
          response['success'] == true ||
          response['status'] == 'success' ||
          response['statusCode'] == 200;

      if (isSuccess) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Batch berhasil diperbarui',
            ),
            backgroundColor: WarnaAplikasi.success,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
      } else {
        final errorMessage =
            response['error']?.toString() ??
            response['message']?.toString() ??
            'Gagal memperbarui batch';

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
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
    _idBarangController.dispose();
    _kodeBatchController.dispose();
    _expiredDateController.dispose();
    _stokBatchController.dispose();
    _sisaStokController.dispose();
    _tglExpiredController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Batch'),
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
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: WarnaAplikasi.info),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Edit data batch ${widget.batch.kodeBatch}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              if (widget.batch.namaBarang != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Barang: ${widget.batch.namaBarang}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ID Barang
                TextFormField(
                  controller: _idBarangController,
                  decoration: const InputDecoration(
                    labelText: 'ID Barang *',
                    hintText: 'Masukkan ID barang',
                    prefixIcon: Icon(Icons.inventory_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ID barang wajib diisi';
                    }
                    if (int.tryParse(value) == null) {
                      return 'ID barang harus angka';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Kode Batch
                TextFormField(
                  controller: _kodeBatchController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Batch *',
                    hintText: 'BATCH001',
                    prefixIcon: Icon(Icons.qr_code_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Kode batch wajib diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Expired Date
                TextFormField(
                  controller: _expiredDateController,
                  decoration: InputDecoration(
                    labelText: 'Expired Date *',
                    hintText: 'YYYY-MM-DD',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () => _selectExpiredDate(context),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  readOnly: true,
                  onTap: () => _selectExpiredDate(context),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Expired date wajib diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Stok Batch
                TextFormField(
                  controller: _stokBatchController,
                  decoration: const InputDecoration(
                    labelText: 'Stok Batch *',
                    hintText: '100',
                    prefixIcon: Icon(Icons.warehouse_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stok batch wajib diisi';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Stok batch harus angka';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Sisa Stok
                TextFormField(
                  controller: _sisaStokController,
                  decoration: const InputDecoration(
                    labelText: 'Sisa Stok',
                    hintText: 'Kosongkan jika sama dengan stok batch',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (int.tryParse(value) == null) {
                        return 'Sisa stok harus angka';
                      }
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Tgl Expired
                TextFormField(
                  controller: _tglExpiredController,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Expired',
                    hintText: 'Kosongkan jika sama dengan expired date',
                    prefixIcon: const Icon(Icons.event_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () => _selectTglExpired(context),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  readOnly: true,
                  onTap: () => _selectTglExpired(context),
                ),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _isLoading ? null : _updateBatch,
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
                          'Update Batch',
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
