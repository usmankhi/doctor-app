class Doctor {
  String id;
  String name;
  String specialty;
  String experience;
  String image;
  double rating;
  bool isAvailable;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.experience,
    required this.image,
    required this.rating,
    required this.isAvailable,
  });

  // Firestore se data lena
  factory Doctor.fromMap(Map<String, dynamic> map, String id) {
    return Doctor(
      id: id,
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      experience: map['experience'] ?? '',
      image: map['image'] ?? '',
      rating: map['rating']?.toDouble() ?? 0.0,
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  // Firestore mein data bhejana
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'experience': experience,
      'image': image,
      'rating': rating,
      'isAvailable': isAvailable,
    };
  }
}