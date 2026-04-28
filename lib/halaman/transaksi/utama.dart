import 'package:flutter/material.dart';
import 'package:projectuas2/halaman/transaksi/tambah.dart';
import 'package:projectuas2/model/transaksi.dart';
import 'package:projectuas2/model/transaksi_repository.dart';

class TransaksiListPage extends StatefulWidget {
  const TransaksiListPage({super.key});

  @override
  State<TransaksiListPage> createState() => _TransaksiListPageState();
}

class _TransaksiListPageState extends State<TransaksiListPage> {
  final TransaksiRepository _repository = TransaksiRepository();
  List<Transaksi> _transaksiList = [];
  bool _isLoading = false;
  String _selectedFilter = 'SEMUA';

  @override
  void initState() {
    super.initState();
    _loadTransaksi();
  }

  Future<void> _loadTransaksi() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final jenis = _selectedFilter == 'SEMUA' ? null : _selectedFilter;
      final data = await _repository.getTransaksi(jenis: jenis);
      if (mounted) {
        setState(() {
          _transaksiList = data;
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

  Future<void> _deleteTransaksi(int id) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Hapus transaksi ini?'),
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
        final result = await _repository.deleteTransaksi(id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Berhasil dihapus')),
        );
        _loadTransaksi(); // Refresh list
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Widget _buildFilterChip(String text) {
    return FilterChip(
      label: Text(text),
      selected: _selectedFilter == text,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedFilter = text);
          _loadTransaksi();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Daftar Transaksi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadTransaksi,
          ),
        ],
        bottom: _isLoading && _transaksiList.isEmpty
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFilterChip('SEMUA'),
                _buildFilterChip('MASUK'),
                _buildFilterChip('KELUAR'),
              ],
            ),
          ),

          if (_isLoading && _transaksiList.isNotEmpty)
            const LinearProgressIndicator(),

          // List transaksi
          Expanded(
            child: _isLoading && _transaksiList.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _transaksiList.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Belum ada transaksi',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'Tekan tombol + di bawah untuk menambahkan',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadTransaksi,
                    child: ListView.builder(
                      itemCount: _transaksiList.length,
                      itemBuilder: (context, index) {
                        final transaksi = _transaksiList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  transaksi.jenisTransaksi == 'MASUK'
                                  ? Colors.green[100]
                                  : Colors.red[100],
                              child: Icon(
                                transaksi.jenisTransaksi == 'MASUK'
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: transaksi.jenisTransaksi == 'MASUK'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            title: Text(transaksi.namaBarang),
                            subtitle: Text(
                              '${transaksi.kodeBatch} • ${transaksi.jumlah} pcs\n'
                              'Oleh: ${transaksi.username} • ${_formatDate(transaksi.tanggalTransaksi)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteTransaksi(transaksi.idTransaksi),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateTransaksiPage(),
            ),
          ).then((value) {
            if (value == true) _loadTransaksi();
          });
        },
        child: const Icon(Icons.add),
        tooltip: 'Tambah Transaksi',
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
