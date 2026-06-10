import 'package:flutter/material.dart';
import '../../helpers/database_helper.dart';
import '../../models/reservation.dart';
import 'reservation_form_screen.dart';
import 'reservation_detail_screen.dart';

class ReservationListScreen extends StatefulWidget {
  const ReservationListScreen({super.key});

  @override
  State<ReservationListScreen> createState() => _ReservationListScreenState();
}

class _ReservationListScreenState extends State<ReservationListScreen> {
  List<Map<String, dynamic>> _reservations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
      SELECT r.*, g.name as guest_name, rm.room_number, rm.type as room_type
      FROM reservations r
      JOIN guests g ON r.guest_id = g.id
      JOIN rooms rm ON r.room_id = rm.id
      ORDER BY r.created_at DESC
    ''');

    setState(() {
      _reservations = result;
      _isLoading = false;
    });
  }

  Future<void> _deleteReservation(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Reservasi'),
        content: const Text('Yakin ingin menghapus reservasi ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      final db = await DatabaseHelper.instance.database;
      await db.delete('reservations', where: 'id = ?', whereArgs: [id]);
      _loadReservations();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservasi'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReservationFormScreen()),
          );
          _loadReservations();
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reservations.isEmpty
              ? const Center(child: Text('Belum ada reservasi.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _reservations.length,
                  itemBuilder: (context, index) {
                    final r = _reservations[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReservationDetailScreen(reservation: r),
                        ),
                      ),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      r['guest_name'].toString(),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _statusColor(r['status'].toString())
                                          .withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      r['status'].toString().toUpperCase(),
                                      style: TextStyle(
                                        color: _statusColor(
                                            r['status'].toString()),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                  '🛏️ Kamar ${r['room_number']} (${r['room_type']})'),
                              Text('📅 Check-in: ${r['check_in']}'),
                              Text('📅 Check-out: ${r['check_out']}'),
                              Text(
                                  '💰 Total: Rp ${double.parse(r['total_price'].toString()).toStringAsFixed(0)}'),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap untuk lihat detail →',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.orange,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.orange),
                                    onPressed: () async {
                                      final reservation = Reservation.fromMap({
                                        'id': r['id'],
                                        'guest_id': r['guest_id'],
                                        'room_id': r['room_id'],
                                        'check_in': r['check_in'],
                                        'check_out': r['check_out'],
                                        'total_price': r['total_price'],
                                        'status': r['status'],
                                        'created_at': r['created_at'],
                                      });
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ReservationFormScreen(
                                              reservation: reservation),
                                        ),
                                      );
                                      _loadReservations();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () =>
                                        _deleteReservation(r['id'] as int),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}