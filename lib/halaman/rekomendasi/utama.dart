import 'package:flutter/material.dart';
import 'package:projectuas2/model/rekomendasi.dart';
import 'package:projectuas2/model/rekomendasi_repository.dart';

class RekomendasiListPage extends StatefulWidget {
  const RekomendasiListPage({super.key});

  @override
  State<RekomendasiListPage> createState() => _RekomendasiListPageState();
}

class _RekomendasiListPageState extends State<RekomendasiListPage> {
  final RekomendasiRepository _repository = RekomendasiRepository();
  List<Rekomendasi> _rekomendasiList = [];
  bool _isLoading = true;
  String _selectedFilter = 'SEMUA';

  @override
  void initState() {
    super.initState();
    _loadRekomendasi();
  }

  Future<void> _loadRekomendasi() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final status = _selectedFilter == 'SEMUA' ? null : _selectedFilter;
      final data = await _repository.getRekomendasi(status: status);

      if (mounted) {
        setState(() {
          _rekomendasiList = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _generateRekomendasi() async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Rekomendasi'),
        content: const Text(
          'Generate rekomendasi baru berdasarkan analisis stok?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Generate'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        setState(() => _isLoading = true);

        final result = await _repository.generateRekomendasi();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Rekomendasi digenerate'),
            duration: const Duration(seconds: 3),
          ),
        );

        await _loadRekomendasi();

        if (mounted) setState(() => _isLoading = false);
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));

        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteRekomendasi(int id) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Hapus rekomendasi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        setState(() => _isLoading = true);

        final result = await _repository.generateRekomendasi();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Rekomendasi digenerate'),
            duration: const Duration(seconds: 3),
          ),
        );

        await _loadRekomendasi();

        if (mounted) setState(() => _isLoading = false);
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));

        setState(() => _isLoading = false);
      }
    }
  }

  void _showRekomendasiDetail(Rekomendasi rekomendasi) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(rekomendasi.jenisIcon, color: rekomendasi.jenisColor),
            const SizedBox(width: 10),
            Text(rekomendasi.jenisLabel),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.medication),
                title: const Text('Nama Barang'),
                subtitle: Text(rekomendasi.namaBarang),
              ),

              ListTile(
                leading: const Icon(Icons.category),
                title: const Text('Kategori'),
                subtitle: Text(rekomendasi.kategori),
              ),

              ListTile(
                leading: const Icon(Icons.factory),
                title: const Text('Supplier'),
                subtitle: Text(rekomendasi.namaSupplier),
              ),

              ListTile(
                leading: const Icon(Icons.inventory),
                title: const Text('Stok'),
                subtitle: Text(
                  '${rekomendasi.totalStok} / ${rekomendasi.stokMinimum}',
                ),
                trailing: rekomendasi.isStokRendah
                    ? const Icon(Icons.warning, color: Colors.orange)
                    : null,
              ),

              const SizedBox(height: 10),
              const Text(
                'Alasan:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(rekomendasi.alasan),

              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Status: ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Chip(
                    label: Text(rekomendasi.statusLabel),
                    backgroundColor: rekomendasi.statusColor.withValues(
                      alpha: 0.2,
                    ),
                    labelStyle: TextStyle(color: rekomendasi.statusColor),
                  ),
                ],
              ),

              Text('Dibuat: ${rekomendasi.formattedDate}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String text) {
    return ChoiceChip(
      label: Text(text),
      selected: _selectedFilter == text,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedFilter = text);
          _loadRekomendasi();
        }
      },
      selectedColor: Colors.blue[100],
      labelStyle: TextStyle(
        color: _selectedFilter == text ? Colors.blue : Colors.black,
        fontWeight: _selectedFilter == text
            ? FontWeight.bold
            : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Rekomendasi Sistem',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadRekomendasi,
          ),
        ],
      ),
      body: Column(
        children: [
          // Tombol Generate
          Card(
            margin: const EdgeInsets.all(12),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.blue, size: 30),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Analisis Otomatis',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Generate rekomendasi berdasarkan stok dan batch',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _generateRekomendasi,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Generate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Status:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('SEMUA'),
                      const SizedBox(width: 8),
                      _buildFilterChip('AKTIF'),
                      const SizedBox(width: 8),
                      _buildFilterChip('DITINJAU'),
                      const SizedBox(width: 8),
                      _buildFilterChip('DITERAPKAN'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _rekomendasiList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _rekomendasiList.length,
                    itemBuilder: (context, index) {
                      final rekom = _rekomendasiList[index];
                      return _buildRekomendasiCard(rekom);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text(
            'Belum ada rekomendasi',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tekan tombol "Generate" untuk membuat rekomendasi',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _generateRekomendasi,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Generate Rekomendasi'),
          ),
        ],
      ),
    );
  }

  Widget _buildRekomendasiCard(Rekomendasi rekom) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: InkWell(
        onTap: () => _showRekomendasiDetail(rekom),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header dengan jenis dan status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: rekom.jenisColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          rekom.jenisIcon,
                          size: 20,
                          color: rekom.jenisColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        rekom.jenisLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: rekom.jenisColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Chip(
                    label: Text(rekom.statusLabel),
                    backgroundColor: rekom.statusColor.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: rekom.statusColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                rekom.namaBarang,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 5),

              Row(
                children: [
                  Icon(Icons.inventory, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 5),
                  Text(
                    'Stok: ${rekom.totalStok} / ${rekom.stokMinimum}',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  if (rekom.isStokRendah)
                    Row(
                      children: [
                        const SizedBox(width: 10),
                        Icon(Icons.warning, size: 16, color: Colors.orange),
                        const SizedBox(width: 2),
                        Text('Rendah', style: TextStyle(color: Colors.orange)),
                      ],
                    ),
                ],
              ),

              const SizedBox(height: 10),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rekom.formattedDate,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: Colors.red,
                        onPressed: () =>
                            _deleteRekomendasi(rekom.idRekomendasi),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
