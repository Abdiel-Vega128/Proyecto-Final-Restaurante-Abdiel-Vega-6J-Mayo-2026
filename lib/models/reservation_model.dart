class ReservationModel {
  final String id;
  final String userId;
  final String userName;
  final DateTime date;
  final String time;
  final int numberOfPeople;
  final String location;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final DateTime createdAt;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.date,
    required this.time,
    required this.numberOfPeople,
    this.location = 'CD. Juárez',
    this.status = 'pending',
    required this.createdAt,
  });

  factory ReservationModel.fromMap(Map<String, dynamic> map, String id) {
    return ReservationModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      date: map['date'] != null
          ? (map['date'] as dynamic).toDate()
          : DateTime.now(),
      time: map['time'] ?? '',
      numberOfPeople: map['numberOfPeople'] ?? 1,
      location: map['location'] ?? 'CD. Juárez',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'date': date,
      'time': time,
      'numberOfPeople': numberOfPeople,
      'location': location,
      'status': status,
      'createdAt': createdAt,
    };
  }
}