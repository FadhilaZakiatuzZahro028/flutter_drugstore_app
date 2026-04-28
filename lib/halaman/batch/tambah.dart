import 'package:flutter/material.dart';
import 'package:projectuas2/konstan/api_constants.dart';
import 'package:projectuas2/konstan/api_service.dart';
import 'package:projectuas2/model/batch.dart';
import 'package:projectuas2/model/barang.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class TambahBatchPage extends StatefulWidget {
  const TambahBatchPage({super.key});

  @override
  State<TambahBatchPage> createState() => _TambahBatchPageState();
}

class _TambahBatchPageState extends State<TambahBatchPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _isLoadingBarang = true;
  List<Barang> _listBarang = [];
  String _errorMessage = '';

  // Controller
  Barang? _selectedBarang;
  final _kodeBatchController = TextEditingController();
  final _expiredDateController = TextEditingController();
  final _stokBatchController = TextEditingController();
  final _sisaStokController = TextEditingController();
  final _tglExpiredController = TextEditingController();

  DateTime? _selectedExpiredDate;

  @override
  void initState() {
    super.initState();
    _fetchBarang();
  }

  Future<void> _fetchBarang() async {
    setState(() {
      _isLoadingBarang = true;
      _errorMessage = '';
    });

    try {
      debugPrint('Mengambil data barang...');
      final response = await _apiService.get(ApiConstants.barangList);

      debugPrint(' Response barang: ${response.runtimeType}');
      debugPrint('Response data: $response');

      if (response is Map) {
        if (response['status'] == true) {
          final data = response['data'];

          if (data is List) {
            // Data adalah List, process seperti biasa
            final List<Barang> barangList = data
                .whereType<Map<String, dynamic>>()
                .map((item) => Barang.fromJson(item))
                .where((barang) => barang.statusBarang == 'Active')
                .toList();

            setState(() {
              _listBarang = barangList;
              _isLoadingBarang = false;
            });
          } else if (data is Map) {
            final List<dynamic>? dataList =
                data['barang'] ?? data['data'] ?? ([data]);

            if (dataList is List) {
              final List<Barang> barangList = dataList
                  .whereType<Map<String, dynamic>>()
                  .map((item) => Barang.fromJson(item))
                  .where((barang) => barang.statusBarang == 'Active')
                  .toList();

              setState(() {
                _listBarang = barangList;
                _isLoadingBarang = false;
              });
            } else {
              setState(() {
                _errorMessage = 'Format data barang tidak valid';
                _isLoadingBarang = false;
              });
            }
          } else {
            setState(() {
              _errorMessage = 'Format data barang tidak valid';
              _isLoadingBarang = false;
            });
          }
        } else {
          setState(() {
            _errorMessage =
                response['message']?.toString() ?? 'Gagal memuat data barang';
            _isLoadingBarang = false;
          });
        }
      } else if (response is List) {
        // Langsung List dari API
        final List<Barang> barangList = response
            .whereType<Map<String, dynamic>>()
            .map((item) => Barang.fromJson(item))
            .where((barang) => barang.statusBarang == 'Active')
            .toList();

        setState(() {
          _listBarang = barangList;
          _isLoadingBarang = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Format response tidak dikenali';
          _isLoadingBarang = false;
        });
      }
    } catch (e) {
      debugPrint(' Error fetch barang: $e');
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _isLoadingBarang = false;
      });
    }
  }

  Future<void> _selectExpiredDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedExpiredDate = picked;
        _expiredDateController.text = picked.toLocal().toString().split(' ')[0];
        if (_tglExpiredController.text.isEmpty) {
          _tglExpiredController.text = picked.toLocal().toString().split(
            ' ',
          )[0];
        }
      });
    }
  }

  Future<void> _selectTglExpired(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiredDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _tglExpiredController.text = picked.toLocal().toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveBatch() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBarang == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pilih barang terlebih dahulu'),
          backgroundColor: WarnaAplikasi.danger,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final batch = Batch(
        idBatch: 0,
        idBarang: _selectedBarang!.idBarang,
        kodeBatch: _kodeBatchController.text,
        expiredDate: _expiredDateController.text,
        stokBatch: int.tryParse(_stokBatchController.text) ?? 0,
        sisaStok: _sisaStokController.text.isNotEmpty
            ? int.tryParse(_sisaStokController.text)
            : null,
        tglExpired: _tglExpiredController.text.isNotEmpty
            ? _tglExpiredController.text
            : null,
      );

      final Map<String, dynamic> batchData = batch.toCreateJson();
      debugPrint(' Data yang dikirim: $batchData');

      final response = await _apiService.post(
        ApiConstants.batchList,
        batchData,
      );

      debugPrint(' Response dari API: $response');

      // PERIKSA RESPONSE
      final bool isSuccess =
          response['status'] == true || response['success'] == true;

      final message =
          response['message']?.toString() ??
          (isSuccess
              ? 'Batch berhasil ditambahkan'
              : 'Gagal menambahkan batch');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isSuccess
              ? WarnaAplikasi.success
              : WarnaAplikasi.danger,
          duration: const Duration(seconds: 3),
        ),
      );

      if (isSuccess) {
        await Future.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;

        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint(' Error save batch: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString().split('\n').first}'),
          backgroundColor: WarnaAplikasi.danger,
          duration: const Duration(seconds: 4),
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
        title: const Text('Tambah Batch Baru'),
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
                          child: Text(
                            'Isi form berikut untuk menambahkan batch baru.',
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

                _isLoadingBarang
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : _errorMessage.isNotEmpty
                    ? Card(
                        color: WarnaAplikasi.danger.withValues(alpha: 0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: WarnaAplikasi.danger,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Gagal memuat data barang',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: WarnaAplikasi.danger,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _errorMessage,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: WarnaAplikasi.danger,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton.icon(
                                      onPressed: _fetchBarang,
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Coba Lagi'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: WarnaAplikasi.danger,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(0, 36),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _listBarang.isEmpty
                    ? Card(
                        color: WarnaAplikasi.warning.withValues(alpha: 0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_outlined,
                                color: WarnaAplikasi.warning,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tidak ada barang aktif',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: WarnaAplikasi.warning,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Tambahkan barang terlebih dahulu sebelum membuat batch',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Barang *',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[400]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Barang>(
                                value: _selectedBarang,
                                isExpanded: true,
                                isDense: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                hint: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4),
                                  child: Text('Pilih barang...'),
                                ),
                                items: _listBarang.map((Barang barang) {
                                  return DropdownMenuItem<Barang>(
                                    value: barang,
                                    child: Text(
                                      '${barang.namaBarang} (ID: ${barang.idBarang})',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (Barang? newValue) {
                                  setState(() {
                                    _selectedBarang = newValue;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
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
                  onPressed:
                      (_isLoading || _isLoadingBarang || _listBarang.isEmpty)
                      ? null
                      : _saveBatch,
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
                          'Simpan Batch',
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
