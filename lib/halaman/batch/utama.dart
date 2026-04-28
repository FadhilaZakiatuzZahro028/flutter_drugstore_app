import 'package:flutter/material.dart';
import 'package:projectuas2/halaman/batch/edit.dart';
import 'package:projectuas2/halaman/batch/tambah.dart';
import 'package:projectuas2/model/batch.dart';
import 'package:projectuas2/konstan/api_constants.dart';
import 'package:projectuas2/konstan/api_service.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class ListBatchPage extends StatefulWidget {
  const ListBatchPage({super.key});

  @override
  State<ListBatchPage> createState() => _ListBatchPageState();
}

class _ListBatchPageState extends State<ListBatchPage> {
  final ApiService _apiService = ApiService();
  List<Batch> _batchList = [];
  List<Batch> _filteredList = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchBatch();
  }

  Future<void> _fetchBatch() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.get(ApiConstants.batchList);

      if (response is List) {
        final List<Batch> batches = response
            .whereType<Map<String, dynamic>>()
            .map((item) => Batch.fromJson(item))
            .toList();

        setState(() {
          _batchList = batches;
          _filteredList = batches;
          _isLoading = false;
        });
      } else if (response is Map && response['error'] != null) {
        setState(() {
          _errorMessage = response['error'].toString();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Format data tidak valid';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _searchBatch(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredList = _batchList;
      } else {
        _filteredList = _batchList.where((batch) {
          return batch.kodeBatch.toLowerCase().contains(query.toLowerCase()) ||
              (batch.namaBarang?.toLowerCase().contains(query.toLowerCase()) ??
                  false);
        }).toList();
      }
    });
  }

  Future<void> _deleteBatch(int idBatch) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Batch'),
        content: const Text('Apakah Anda yakin ingin menghapus batch ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await _apiService.delete(ApiConstants.batchList, {
        'id_batch': idBatch,
      });

      if ((response['success'] == true || response['status'] == 'success')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Batch berhasil dihapus',
            ),
            backgroundColor: WarnaAplikasi.success,
            duration: const Duration(seconds: 2),
          ),
        );
        await _fetchBatch();
      } else if (response['error'] != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'].toString()),
            backgroundColor: WarnaAplikasi.danger,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Gagal menghapus batch'),
            backgroundColor: WarnaAplikasi.danger,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: WarnaAplikasi.danger,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Color _getExpiredColor(Batch batch) {
    if (batch.expiredDate.isEmpty) return WarnaAplikasi.grey600;

    final expiredDate = DateTime.tryParse(batch.expiredDate);
    if (expiredDate == null) return WarnaAplikasi.grey600;

    final now = DateTime.now();
    final difference = expiredDate.difference(now).inDays;

    if (difference < 0) return WarnaAplikasi.danger;
    if (difference <= 30) return WarnaAplikasi.warning;
    return WarnaAplikasi.success;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: WarnaAplikasi.danger,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _fetchBatch,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: WarnaAplikasi.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _buildContent(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TambahBatchPage()),
          ).then((_) => _fetchBatch());
        },
        backgroundColor: WarnaAplikasi.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.surface,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari batch atau barang...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceBright,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: _searchBatch,
          ),
        ),

        // Statistik
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Theme.of(context).colorScheme.surface,
          child: Row(
            children: [
              _buildStatCard(
                title: 'Total Batch',
                value: _batchList.length.toString(),
                color: WarnaAplikasi.primary,
                icon: Icons.inventory_2_outlined,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                title: 'Total Stok',
                value: _batchList
                    .fold<int>(0, (sum, batch) => sum + batch.stokBatch)
                    .toString(),
                color: WarnaAplikasi.info,
                icon: Icons.warehouse_outlined,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                title: 'Akan Expired',
                value: _batchList
                    .where((batch) {
                      if (batch.expiredDate.isEmpty) return false;
                      final expiredDate = DateTime.tryParse(batch.expiredDate);
                      if (expiredDate == null) return false;
                      final now = DateTime.now();
                      final difference = expiredDate.difference(now).inDays;
                      return difference <= 30 && difference >= 0;
                    })
                    .length
                    .toString(),
                color: WarnaAplikasi.warning,
                icon: Icons.warning_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        Expanded(
          child: _filteredList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchQuery.isEmpty
                            ? Icons.inventory_2_outlined
                            : Icons.search_off_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty
                            ? 'Belum ada batch'
                            : 'Tidak ditemukan batch "$_searchQuery"',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                      if (_searchQuery.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TambahBatchPage(),
                                ),
                              ).then((_) => _fetchBatch());
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah Batch Pertama'),
                          ),
                        ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchBatch,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredList.length,
                    itemBuilder: (context, index) {
                      final batch = _filteredList[index];
                      return _buildBatchCard(batch);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchCard(Batch batch) {
    final expiredColor = _getExpiredColor(batch);
    final expiredDate = DateTime.tryParse(batch.expiredDate);
    final now = DateTime.now();
    final difference = expiredDate?.difference(now).inDays ?? 0;

    String statusText = 'Tidak ada info';
    if (expiredDate != null) {
      if (difference < 0) {
        statusText = 'Sudah Expired';
      } else if (difference <= 30) {
        statusText = '$difference hari lagi';
      } else {
        statusText = 'Masih lama';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: expiredColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: expiredColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Baris 1: Kode Batch
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              batch.kodeBatch,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: expiredColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: expiredColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: expiredColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Baris 2: Nama Barang
                      if (batch.namaBarang != null)
                        Text(
                          batch.namaBarang!,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[800],
                          ),
                        ),

                      const SizedBox(height: 4),

                      // Baris 3: Kategori
                      if (batch.kategori != null)
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: WarnaAplikasi.info.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                batch.kategori!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: WarnaAplikasi.info,
                                ),
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          // Expired Date
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: expiredColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Expired:',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  batch.expiredDate.isNotEmpty
                                      ? batch.expiredDate.substring(0, 10)
                                      : '-',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: expiredColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            width: 1,
                            height: 30,
                            color: Colors.grey[300],
                          ),

                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.inventory_outlined,
                                        size: 14,
                                        color: WarnaAplikasi.info,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Stok:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${batch.stokBatch}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: WarnaAplikasi.info,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                PopupMenuButton(
                  icon: const Icon(Icons.more_vert, size: 20),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit,
                            size: 18,
                            color: WarnaAplikasi.primary,
                          ),
                          const SizedBox(width: 8),
                          const Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete,
                            size: 18,
                            color: WarnaAplikasi.danger,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditBatchPage(batch: batch),
                        ),
                      ).then((_) => _fetchBatch());
                    } else if (value == 'delete') {
                      _deleteBatch(batch.idBatch);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  // ID Batch
                  Row(
                    children: [
                      Icon(Icons.tag, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'ID: ${batch.idBatch}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Tanggal Dibuat
                  if (batch.createdAt != null && batch.createdAt!.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 12,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Dibuat: ${batch.createdAt!.substring(0, 10)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
