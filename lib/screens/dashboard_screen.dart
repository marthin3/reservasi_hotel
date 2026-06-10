import 'package:sqflite/sqflite.dart';
import '../helpers/database_helper.dart';
import 'package:flutter/material.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'rooms/room_list_screen.dart';
import 'guest/guest_list_screen.dart';
import 'reservation/reservation_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  final User user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _totalKamar = 0;
  int _totalTamu = 0;
  int _totalReservasi = 0;
  int _kamarTersedia = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistik();
  }

  Future<void> _loadStatistik() async {
    final db = await DatabaseHelper.instance.database;

    final kamar = await db.rawQuery('SELECT COUNT(*) as total FROM rooms');
    final tamu = await db.rawQuery('SELECT COUNT(*) as total FROM guests');
    final reservasi = await db.rawQuery('SELECT COUNT(*) as total FROM reservations');
    final tersedia = await db.rawQuery(
        "SELECT COUNT(*) as total FROM rooms WHERE status = 'available'");

    setState(() {
      _totalKamar = Sqflite.firstIntValue(kamar) ?? 0;
      _totalTamu = Sqflite.firstIntValue(tamu) ?? 0;
      _totalReservasi = Sqflite.firstIntValue(reservasi) ?? 0;
      _kamarTersedia = Sqflite.firstIntValue(tersedia) ?? 0;
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi,';
    if (hour < 15) return 'Selamat Siang,';
    if (hour < 18) return 'Selamat Sore,';
    return 'Selamat Malam,';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStatistik,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Greeting Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue[800]!, Colors.blue[600]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.hotel, color: Colors.white, size: 28),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'The Marthin Grand Hotel',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white30, height: 20),
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                          color: Colors.blue[100], fontSize: 13),
                    ),
                    Text(
                      widget.user.username.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                            Text(
                          _getFormattedDate(),
                          style: TextStyle(
                              color: Colors.blue[100], fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Statistik Row
              Row(
                children: [
                  _StatCard(
                    label: 'Total Kamar',
                    value: '$_totalKamar',
                    icon: Icons.bed,
                    color: Colors.indigo,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    label: 'Tersedia',
                    value: '$_kamarTersedia',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    label: 'Tamu',
                    value: '$_totalTamu',
                    icon: Icons.people,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    label: 'Reservasi',
                    value: '$_totalReservasi',
                    icon: Icons.book_online,
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'Menu Utama',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Grid Menu
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  _MenuCard(
                    icon: Icons.bed,
                    label: 'Manajemen\nKamar',
                    color: Colors.indigo,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RoomListScreen()),
                      );
                      _loadStatistik();
                    },
                  ),
                  _MenuCard(
                    icon: Icons.people,
                    label: 'Manajemen\nTamu',
                    color: Colors.teal,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const GuestListScreen()),
                      );
                      _loadStatistik();
                    },
                  ),
                  _MenuCard(
                    icon: Icons.book_online,
                    label: 'Reservasi',
                    color: Colors.orange,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const ReservationListScreen()),
                      );
                      _loadStatistik();
                    },
                  ),
                  _MenuCard(
                    icon: Icons.logout,
                    label: 'Logout',
                    color: Colors.red,
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LoginScreen()),
                    ),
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

// Widget Statistik Card
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget Menu Card
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}