class Guest {
  final int? id;
  final String name;
  final String phone;
  final String? idCardPhoto; // ← ganti dari String idCard
  final String? address;

  Guest({
    this.id,
    required this.name,
    required this.phone,
    this.idCardPhoto, // ← opsional sekarang
    this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'id_card': idCardPhoto, // ← tetap pakai key id_card di database
      'address': address,
    };
  }

  factory Guest.fromMap(Map<String, dynamic> map) {
    return Guest(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      idCardPhoto: map['id_card'],
      address: map['address'],
    );
  }
}