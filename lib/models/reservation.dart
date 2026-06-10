class Reservation {
  final int? id;
  final int guestId;
  final int roomId;
  final String checkIn;
  final String checkOut;
  final double totalPrice;
  final String status;
  final String createdAt;

  Reservation({
    this.id,
    required this.guestId,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'guest_id': guestId,
      'room_id': roomId,
      'check_in': checkIn,
      'check_out': checkOut,
      'total_price': totalPrice,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'],
      guestId: map['guest_id'],
      roomId: map['room_id'],
      checkIn: map['check_in'],
      checkOut: map['check_out'],
      totalPrice: map['total_price'],
      status: map['status'],
      createdAt: map['created_at'],
    );
  }
}