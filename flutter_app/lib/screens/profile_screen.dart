import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';
import 'favorite_screen.dart';
import 'address_screen.dart';
import 'settings_screen.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _orderCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrderCount();
  }

  Future<void> _fetchOrderCount() async {
    try {
      final response = await ApiService.get('/order/current/user');
      if (mounted) {
        setState(() {
          _orderCount = (response['data'] as List).length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getLevel() {
    if (_orderCount < 3) return 'BRONZE';
    if (_orderCount < 5) return 'SILVER';
    return 'GOLD';
  }

  Color _getLevelColor() {
    if (_orderCount < 3) return Colors.brown;
    if (_orderCount < 5) return Colors.blueGrey;
    return Colors.amber[700]!;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Text('PROFIL', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w300)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[100],
                        child: Icon(Icons.person_outline, size: 50, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getLevelColor().withOpacity(0.1),
                      border: Border.all(color: _getLevelColor().withOpacity(0.5)),
                    ),
                    child: Text(
                      _getLevel(),
                      style: TextStyle(color: _getLevelColor(), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 24),
            Text(
              user?.name ?? 'Pengguna',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.email ?? '',
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 40),
            _buildProfileItem(context, Icons.shopping_bag_outlined, 'Pesanan Saya', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => OrderHistoryScreen()));
            }),
            _buildProfileItem(context, Icons.favorite_border, 'Favorit', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => FavoriteScreen()));
            }),
            _buildProfileItem(context, Icons.location_on_outlined, 'Alamat Pengiriman', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AddressScreen()));
            }),
            _buildProfileItem(context, Icons.settings_outlined, 'Pengaturan Akun', () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen()));
            }),
            SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: Size(double.infinity, 56),
                side: BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await auth.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (route) => false,
                );
              },
              child: Text('LOGOUT', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black54),
            SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
