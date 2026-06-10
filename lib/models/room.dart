class Room {
  final int? id;
  final String roomNumber;
  final String type;
  final double pricePerNight;
  final String status;
  final String? description;

  Room({
    this.id,
    required this.roomNumber,
    required this.type,
    required this.pricePerNight,
    this.status = 'available',
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'room_number': roomNumber,
      'type': type,
      'price_per_night': pricePerNight,
      'status': status,
      'description': description,
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'],
      roomNumber: map['room_number'],
      type: map['type'],
      pricePerNight: map['price_per_night'],
      status: map['status'],
      description: map['description'],
    );
  }
}