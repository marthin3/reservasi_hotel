import 'package:flutter/material.dart';
import '../../helpers/database_helper.dart';
import '../../models/guest.dart';
import '../../models/room.dart';
import '../../models/reservation.dart';

class ReservationFormScreen extends StatefulWidget {
  final Reservation? reservation;
  const ReservationFormScreen({super.key, this.reservation});

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  List<Guest> _guests = [];
  List<Room> _rooms = [];

  Guest? _selectedGuest;
  Room? _selectedRoom;
  String _selectedStatus = 'pending';

  DateTime? _checkIn;
  DateTime? _checkOut;

  bool _isLoading = true;
  bool get _isEditing => widget.reservation != null;

  final List<String> _statuses = ['pending', 'confirmed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = await DatabaseHelper.instance.database;

    final guestResult = await db.query('guests', orderBy: 'name ASC');
    final roomResult = await db.query('rooms', orderBy: 'room_number ASC');

    setState(() {
      _guests = guestResult.map((e) => Guest.fromMap(e)).toList();
      _rooms = roomResult.map((e) => Room.fromMap(e)).toList();

      if (_isEditing) {
        _selectedGuest = _guests.firstWhere(
            (g) => g.id == widget.reservation!.guestId,
            orElse: () => _guests.first);
        _selectedRoom = _rooms.firstWhere(
            (r) => r.id == widget.reservation!.roomId,
            orElse: () => _rooms.first);
        _selectedStatus = widget.reservation!.status;
        _checkIn = DateTime.parse(widget.reservation!.checkIn);
        _checkOut = DateTime.parse(widget.reservation!.checkOut);
      }

      _isLoading = false;
    });
  }

  double _calculateTotal() {
    if (_selectedRoom == null || _checkIn == null || _checkOut == null) {
      return 0;
    }
    final nights = _checkOut!.difference(_checkIn!).inDays;
    return nights > 0 ? nights * _selectedRoom!.pricePerNight : 0;
  }

  Future<void> _pickDate(bool isCheckIn) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? (_checkIn ?? now) : (_checkOut ?? now.add(const Duration(days: 1))),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkIn = picked;
          if (_checkOut != null && _checkOut!.isBefore(_checkIn!)) {
            _checkOut = null;
          }
        } else {
          _checkOut = picked;
        }
      });
    }
  }

  Future<void> _saveReservation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGuest == null) {
      _showMessage('Pilih tamu terlebih dahulu!');
      return;
    }
    if (_selectedRoom == null) {
      _showMessage('Pilih kamar terlebih dahulu!');
      return;
    }
    if (_checkIn == null || _checkOut == null) {
      _showMessage('Tanggal check-in dan check-out wajib dipilih!');
      return;
    }
    if (!_checkOut!.isAfter(_checkIn!)) {
      _showMessage('Check-out harus setelah check-in!');
      return;
    }

    final reservation = Reservation(
      id: widget.reservation?.id,
      guestId: _selectedGuest!.id!,
      roomId: _selectedRoom!.id!,
      checkIn: _checkIn!.toIso8601String().split('T')[0],
      checkOut: _checkOut!.toIso8601String().split('T')[0],
      totalPrice: _calculateTotal(),
      status: _selectedStatus,
      createdAt: DateTime.now().toIso8601String(),
    );

    final db = await DatabaseHelper.instance.database;

    if (_isEditing) {
      await db.update('reservations', reservation.toMap(),
          where: 'id = ?', whereArgs: [reservation.id]);
    } else {
      await db.insert('reservations', reservation.toMap());
      // Update status kamar jadi booked
      await db.update(
        'rooms',
        {'status': 'booked'},
        where: 'id = ?',
        whereArgs: [_selectedRoom!.id],
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Reservasi' : 'Tambah Reservasi'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pilih Tamu
                    DropdownButtonFormField<Guest>(
                      value: _selectedGuest,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Tamu',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      items: _guests
                          .map((g) => DropdownMenuItem(
                              value: g, child: Text(g.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedGuest = v),
                      validator: (v) => v == null ? 'Pilih tamu' : null,
                    ),
                    const SizedBox(height: 16),

                    // Pilih Kamar
                    DropdownButtonFormField<Room>(
                      value: _selectedRoom,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Kamar',
                        prefixIcon: Icon(Icons.bed),
                        border: OutlineInputBorder(),
                      ),
                      items: _rooms
                          .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text(
                                    'Kamar ${r.roomNumber} - ${r.type} (Rp ${r.pricePerNight.toStringAsFixed(0)})'),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedRoom = v),
                      validator: (v) => v == null ? 'Pilih kamar' : null,
                    ),
                    const SizedBox(height: 16),

                    // Check-in
                    GestureDetector(
                      onTap: () => _pickDate(true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: Colors.grey),
                            const SizedBox(width: 12),
                            Text(
                              _checkIn == null
                                  ? 'Pilih Tanggal Check-in'
                                  : 'Check-in: ${_checkIn!.toIso8601String().split('T')[0]}',
                              style: TextStyle(
                                  color: _checkIn == null
                                      ? Colors.grey
                                      : Colors.black),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Check-out
                    GestureDetector(
                      onTap: () => _pickDate(false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: Colors.grey),
                            const SizedBox(width: 12),
                            Text(
                              _checkOut == null
                                  ? 'Pilih Tanggal Check-out'
                                  : 'Check-out: ${_checkOut!.toIso8601String().split('T')[0]}',
                              style: TextStyle(
                                  color: _checkOut == null
                                      ? Colors.grey
                                      : Colors.black),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status Reservasi',
                        prefixIcon: Icon(Icons.info_outline),
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedStatus = v!),
                    ),
                    const SizedBox(height: 20),

                    // Total Harga
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.orange.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Estimasi Total',
                              style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${_calculateTotal().toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          if (_checkIn != null && _checkOut != null)
                            Text(
                              '${_checkOut!.difference(_checkIn!).inDays} malam x Rp ${_selectedRoom?.pricePerNight.toStringAsFixed(0) ?? 0}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _saveReservation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          _isEditing
                              ? 'Simpan Perubahan'
                              : 'Buat Reservasi',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}