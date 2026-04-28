import 'package:flutter/material.dart';
import 'package:projectuas2/halaman/barang/utama.dart';
import 'package:projectuas2/halaman/batch/utama.dart';
import 'package:projectuas2/halaman/rekomendasi/utama.dart';
import 'package:projectuas2/halaman/transaksi/tambah.dart';
import 'package:projectuas2/halaman/transaksi/utama.dart';
import 'package:projectuas2/model/home.dart';
import 'package:projectuas2/model/home_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeRepository _repository = HomeRepository();

  HomeStats _stats = HomeStats.empty();
  List<Map<String, dynamic>> _recentTransaksi = [];
  List<Map<String, dynamic>> _stokKritis = [];
  List<Map<String, dynamic>> _batchAkanExpired = [];
  bool _isLoading = true;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _repository.getHomeStats(),
        _repository.getRecentTransaksi(),
        _repository.getStokKritis(),
        _repository.getBatchAkanExpired(),
      ]);

      if (mounted) {
        setState(() {
          _stats = results[0] as HomeStats;
          _recentTransaksi = results[1] as List<Map<String, dynamic>>;
          _stokKritis = results[2] as List<Map<String, dynamic>>;
          _batchAkanExpired = results[3] as List<Map<String, dynamic>>;
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    await _loadHomeData();
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          height: 130,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  if (onTap != null)
                    Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
    VoidCallback? seeAll,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (seeAll != null)
                TextButton(onPressed: seeAll, child: const Text('Lihat Semua')),
            ],
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildTransaksiItem(Map<String, dynamic> transaksi) {
    final jenis = transaksi['jenis_transaksi']?.toString() ?? '';
    final namaBarang = transaksi['nama_barang']?.toString() ?? '';
    final jumlah = transaksi['jumlah']?.toString() ?? '0';
    final tanggal = transaksi['tanggal_transaksi']?.toString() ?? '';

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: jenis == 'MASUK' ? Colors.green[100] : Colors.red[100],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          jenis == 'MASUK' ? Icons.arrow_downward : Icons.arrow_upward,
          color: jenis == 'MASUK' ? Colors.green : Colors.red,
          size: 18,
        ),
      ),
      title: Text(namaBarang, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        '$jumlah pcs • $tanggal',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }

  Widget _buildStokKritisItem(Map<String, dynamic> barang) {
    final namaBarang = barang['nama_barang']?.toString() ?? '';
    final stok = int.tryParse(barang['total_stok']?.toString() ?? '0') ?? 0;
    final stokMin =
        int.tryParse(barang['stok_minimum']?.toString() ?? '0') ?? 0;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.orange[100],
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.warning, color: Colors.orange, size: 18),
      ),
      title: Text(namaBarang, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        'Stok: $stok / Minimum: $stokMin',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Chip(
        label: Text(
          '${stokMin - stok} kurang',
          style: const TextStyle(fontSize: 10),
        ),
        backgroundColor: Colors.orange[100],
        labelStyle: const TextStyle(color: Colors.orange),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }

  Widget _buildBatchExpiredItem(Map<String, dynamic> batch) {
    final kodeBatch = batch['kode_batch']?.toString() ?? '';
    final namaBarang = batch['nama_barang']?.toString() ?? '';
    final expiredDate = batch['expired_date']?.toString() ?? '';
    final hariMenuju = batch['hari_menuju_expired'] ?? 0;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.red[100],
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.calendar_today, color: Colors.red, size: 18),
      ),
      title: Text(namaBarang, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        '$kodeBatch • Exp: $expiredDate',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Chip(
        label: Text('$hariMenuju hari', style: const TextStyle(fontSize: 10)),
        backgroundColor: Colors.red[100],
        labelStyle: const TextStyle(color: Colors.red),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Home',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.grey[700]),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 0.9,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        children: [
                          _buildStatCard(
                            icon: Icons.inventory,
                            color: Colors.blue,
                            title: 'Total Barang',
                            value: _stats.totalBarang.toString(),
                            subtitle: 'Aktif',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const BarangPage(),
                                ),
                              );
                            },
                          ),
                          _buildStatCard(
                            icon: Icons.layers,
                            color: Colors.green,
                            title: 'Total Batch',
                            value: _stats.totalBatch.toString(),
                            subtitle: 'Dalam sistem',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ListBatchPage(),
                                ),
                              );
                            },
                          ),
                          _buildStatCard(
                            icon: Icons.swap_vert,
                            color: Colors.purple,
                            title: 'Transaksi Hari Ini',
                            value: _stats.totalTransaksiHariIni.toString(),
                            subtitle: 'MASUK & KELUAR',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const TransaksiListPage(),
                                ),
                              );
                            },
                          ),
                          _buildStatCard(
                            icon: Icons.warning,
                            color: Colors.orange,
                            title: 'Stok Kritis',
                            value: _stats.totalStokKritis.toString(),
                            subtitle: 'Perlu perhatian',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const BarangPage(),
                                ),
                              );
                            },
                          ),
                          _buildStatCard(
                            icon: Icons.calendar_today,
                            color: Colors.red,
                            title: 'Akan Expired',
                            value: _stats.totalAkanExpired.toString(),
                            subtitle: '30 hari ke depan',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ListBatchPage(),
                                ),
                              );
                            },
                          ),
                          _buildStatCard(
                            icon: Icons.auto_awesome,
                            color: Colors.teal,
                            title: 'Rekomendasi',
                            value: _stats.totalRekomendasiAktif.toString(),
                            subtitle: 'Aktif',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const RekomendasiListPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    if (_recentTransaksi.isNotEmpty)
                      _buildSection(
                        title: 'Transaksi Terbaru',
                        seeAll: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TransaksiListPage(),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: _recentTransaksi
                                .map(
                                  (transaksi) => _buildTransaksiItem(transaksi),
                                )
                                .toList(),
                          ),
                        ),
                      ),

                    if (_recentTransaksi.isNotEmpty) const SizedBox(height: 16),

                    if (_stokKritis.isNotEmpty)
                      _buildSection(
                        title: 'Stok Kritis',
                        seeAll: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BarangPage(),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: _stokKritis
                                .map((barang) => _buildStokKritisItem(barang))
                                .toList(),
                          ),
                        ),
                      ),

                    if (_stokKritis.isNotEmpty) const SizedBox(height: 16),

                    if (_batchAkanExpired.isNotEmpty)
                      _buildSection(
                        title: 'Batch Akan Expired',
                        seeAll: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ListBatchPage(),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: _batchAkanExpired
                                .map((batch) => _buildBatchExpiredItem(batch))
                                .toList(),
                          ),
                        ),
                      ),

                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aksi Cepat',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const CreateTransaksiPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text(
                                    'Tambah Transaksi',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RekomendasiListPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.auto_awesome,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Generate Rekomendasi',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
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
            ),
    );
  }
}
