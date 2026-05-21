class Doctor {
  String id;
  String name;
  String specialty;
  String experience;
  String image;
  double rating;
  bool isAvailable;
  String status; 
  String email;
  String uid;
  List<String> availableDays;
  String startTime;
  String endTime;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.experience,
    required this.image,
    required this.rating,
    required this.isAvailable,
    required this.status,
    required this.email,
    required this.uid,
    required this.availableDays,
    required this.startTime,
    required this.endTime,
  });

  factory Doctor.fromMap(Map<String, dynamic> map, String id) {
    return Doctor(
      id: id,
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      experience: map['experience'] ?? '',
      image: map['image'] ?? '',
      rating: map['rating']?.toDouble() ?? 0.0,
      isAvailable: map['isAvailable'] ?? true,
      status: map['status'] ?? 'pending',
      email: map['email'] ?? '',
      uid: map['uid'] ?? '',
      availableDays: List<String>.from(map['availableDays'] ?? []),
      startTime: map['startTime'] ?? '09:00 AM',
      endTime: map['endTime'] ?? '05:00 PM',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'experience': experience,
      'image': image,
      'rating': rating,
      'isAvailable': isAvailable,
      'status': status,
      'email': email,
      'uid': uid,
      'availableDays': availableDays,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}