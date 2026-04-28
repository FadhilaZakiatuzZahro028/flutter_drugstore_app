import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:projectuas2/tema/theme_provider.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSectionHeader(
                  icon: Icons.palette_outlined,
                  title: 'Tampilan',
                  subtitle: 'Atur tampilan aplikasi',
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      // Mode Gelap
                      ListTile(
                        leading: Icon(
                          themeProvider.isDarkMode
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Mode Gelap'),
                        subtitle: Text(
                          themeProvider.isDarkMode
                              ? 'Tema gelap aktif'
                              : 'Tema terang aktif',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (value) => themeProvider.toggleTheme(),
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.contrast_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Kontras Tinggi'),
                        subtitle: const Text(
                          'Tingkatkan kontras untuk visibilitas lebih baik',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {},
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                _buildSectionHeader(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi',
                  subtitle: 'Atur pemberitahuan aplikasi',
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.notifications_active_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Notifikasi Stok Rendah'),
                        subtitle: const Text(
                          'Dapatkan pemberitahuan saat stok hampir habis',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {},
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.timer_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Notifikasi Expired'),
                        subtitle: const Text(
                          'Peringatan untuk barang yang akan expired',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {},
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.recommend_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Notifikasi Rekomendasi'),
                        subtitle: const Text(
                          'Pemberitahuan untuk rekomendasi restock',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {},
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                _buildSectionHeader(
                  icon: Icons.security_outlined,
                  title: 'Keamanan',
                  subtitle: 'Pengaturan keamanan akun',
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.fingerprint_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Login dengan Sidik Jari'),
                        subtitle: const Text(
                          'Aktifkan autentikasi biometrik',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {},
                          activeThumbColor: WarnaAplikasi.primary,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.password_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Ganti Password'),
                        subtitle: const Text(
                          'Ubah kata sandi akun Anda',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                _buildSectionHeader(
                  icon: Icons.settings_outlined,
                  title: 'Umum',
                  subtitle: 'Pengaturan umum aplikasi',
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.language_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Bahasa'),
                        subtitle: const Text(
                          'Indonesia',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.date_range_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Format Tanggal'),
                        subtitle: const Text(
                          'DD/MM/YYYY',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.help_outline_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Pusat Bantuan'),
                        subtitle: const Text(
                          'Lihat panduan dan FAQ',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                _buildSectionHeader(
                  icon: Icons.info_outline,
                  title: 'Tentang Aplikasi',
                  subtitle: 'Informasi tentang aplikasi',
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.badge_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Versi Aplikasi'),
                        subtitle: const Text(
                          '1.0.0 (Build 100)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.update_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Pembaruan Terakhir'),
                        subtitle: const Text(
                          '1 Januari 2024',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.privacy_tip_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Kebijakan Privasi'),
                        subtitle: const Text(
                          'Baca kebijakan privasi kami',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.description_outlined,
                          color: WarnaAplikasi.primary,
                        ),
                        title: const Text('Syarat & Ketentuan'),
                        subtitle: const Text(
                          'Baca syarat penggunaan',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                Card(
                  margin: const EdgeInsets.only(bottom: 24),
                  color: Colors.red.withValues(alpha: 0.05),
                  child: ListTile(
                    leading: Icon(
                      Icons.restart_alt_outlined,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'Reset Pengaturan',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: const Text(
                      'Kembalikan semua pengaturan ke default',
                      style: TextStyle(fontSize: 12, color: Colors.red),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: Colors.red.withValues(alpha: 0.7),
                    ),
                    onTap: () => _showResetConfirmation(context),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    children: [
                      Text(
                        'Apotek Inventory v1.0.0',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '© 2024 Apotek Inventory. All rights reserved.',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.3),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: WarnaAplikasi.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: WarnaAplikasi.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Reset Pengaturan',
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          'Apakah Anda yakin ingin mengembalikan semua pengaturan ke default? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengaturan telah direset ke default'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
