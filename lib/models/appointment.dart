class Appointment {
  String id;
  String doctorId;
  String doctorName;
  String userId;
  String userName;
  String date;
  String time;
  String status;
  bool rated;

  Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.userId,
    required this.userName,
    required this.date,
    required this.time,
    required this.status,
    this.rated = false,
  });

  factory Appointment.fromMap(Map<String, dynamic> map, String id) {
    return Appointment(
      id: id,
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      status: map['status'] ?? 'pending',
      rated: map['rated'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'doctorName': doctorName,
      'userId': userId,
      'userName': userName,
      'date': date,
      'time': time,
      'status': status,
      'rated': rated,
    };
  }
}