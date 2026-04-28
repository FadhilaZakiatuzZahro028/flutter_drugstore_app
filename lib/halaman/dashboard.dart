import 'package:flutter/material.dart';
import 'package:projectuas2/halaman/barang/utama.dart';
import 'package:projectuas2/halaman/batch/utama.dart';
import 'package:projectuas2/halaman/home.dart';
import 'package:projectuas2/halaman/rekomendasi/utama.dart';
import 'package:projectuas2/halaman/settings/utama.dart';
import 'package:projectuas2/halaman/suppliers/utama.dart';
import 'package:projectuas2/halaman/transaksi/utama.dart';

class DashboardPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const DashboardPage({super.key, required this.userData});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  String _selectedMenu = 'Dashboard';

  final List<Widget> _pages = [
    const HomePage(),
    const BarangPage(),
    const ListBatchPage(),
    const SuppliersPage(),
    const TransaksiListPage(),
    const RekomendasiListPage(),
    const SettingsPage(),
  ];

  final List<String> _menuNames = [
    'Dashboard',
    'Barang',
    'Batch',
    'Suppliers',
    'Transaksi',
    'Rekomendasi',
    'Settings',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _selectedMenu = _menuNames[index];
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_selectedMenu), centerTitle: true),
      drawer: _buildDrawer(),
      body: _pages[_selectedIndex],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              widget.userData['username'] ?? 'Admin',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            accountEmail: const Text('Role: Administrator'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (int i = 0; i < _menuNames.length; i++)
                  _buildMenuItem(
                    icon: _getIconForMenu(i),
                    title: _menuNames[i],
                    index: i,
                  ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: _logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      selected: isSelected,
      onTap: () => _onItemTapped(index),
    );
  }

  IconData _getIconForMenu(int index) {
    switch (index) {
      case 0:
        return Icons.dashboard_outlined;
      case 1:
        return Icons.inventory_2_outlined;
      case 2:
        return Icons.batch_prediction_outlined;
      case 3:
        return Icons.business_outlined;
      case 4:
        return Icons.receipt_long_outlined;
      case 5:
        return Icons.recommend_outlined;
      case 6:
        return Icons.settings_outlined;
      default:
        return Icons.help_outline;
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/');
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
