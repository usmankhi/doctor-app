import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  Future<User?> signupUser(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _firestore.collection('users').doc(result.user!.uid).set({
        'name': name,
        'email': email,
        'role': 'user',
      });
      return result.user;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<User?> signupDoctor(String email, String password, String name,
      String specialty, String experience) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      Doctor doctor = Doctor(
        id: '',
        name: name,
        specialty: specialty,
        experience: experience,
        image: '',
        rating: 0.0,
        isAvailable: true,
        status: 'pending',
        email: email,
        uid: result.user!.uid,
        availableDays: [],
        startTime: '09:00 AM',
        endTime: '05:00 PM',
      );
      await _firestore.collection('doctors').add(doctor.toMap());
      await _firestore.collection('users').doc(result.user!.uid).set({
        'name': name,
        'email': email,
        'role': 'doctor',
      });
      return result.user;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<String> getUserRole(String uid) async {
    DocumentSnapshot doc =
        await _firestore.collection('users').doc(uid).get();
    return doc['role'] ?? 'user';
  }


  Stream<List<Doctor>> getApprovedDoctors() {
    return _firestore
        .collection('doctors')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Doctor.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Doctor>> getPendingDoctors() {
    return _firestore
        .collection('doctors')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Doctor.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Doctor>> getAllDoctors() {
    return _firestore.collection('doctors').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Doctor.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<Doctor?> getDoctorByUid(String uid) async {
    QuerySnapshot snapshot = await _firestore
        .collection('doctors')
        .where('uid', isEqualTo: uid)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return Doctor.fromMap(
          snapshot.docs.first.data() as Map<String, dynamic>,
          snapshot.docs.first.id);
    }
    return null;
  }

  Future<void> updateDoctorStatus(String id, String status) async {
    await _firestore.collection('doctors').doc(id).update({'status': status});
  }

  Future<void> updateDoctorSchedule(String id, List<String> days,
      String startTime, String endTime) async {
    await _firestore.collection('doctors').doc(id).update({
      'availableDays': days,
      'startTime': startTime,
      'endTime': endTime,
    });
  }

  Future<void> addDoctor(Doctor doctor) async {
    await _firestore.collection('doctors').add(doctor.toMap());
  }

  Future<void> deleteDoctor(String id) async {
    await _firestore.collection('doctors').doc(id).delete();
  }


  Future<void> bookAppointment(Appointment appointment) async {
    await _firestore.collection('appointments').add(appointment.toMap());
  }

  Stream<List<Appointment>> getUserAppointments(String userId) {
    return _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Appointment>> getDoctorAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Appointment>> getAllAppointments() {
    return _firestore.collection('appointments').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> updateAppointmentStatus(String id, String status) async {
    await _firestore
        .collection('appointments')
        .doc(id)
        .update({'status': status});
  }

  Future<List<Appointment>> getBookedAppointments(
      String doctorId, String date) async {
    QuerySnapshot snapshot = await _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .get();
    return snapshot.docs
        .map((doc) =>
            Appointment.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

   Future<void> rateDoctor(
    String appointmentId, String doctorId, double rating) async {
  await _firestore
      .collection('appointments')
      .doc(appointmentId)
      .update({'rated': true, 'userRating': rating});

  QuerySnapshot snapshot = await _firestore
      .collection('appointments')
      .where('doctorId', isEqualTo: doctorId)
      .where('rated', isEqualTo: true)
      .get();

  if (snapshot.docs.isNotEmpty) {
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc['userRating'] ?? 0).toDouble();
    }
    double average = total / snapshot.docs.length;
    double rounded = double.parse(average.toStringAsFixed(1));
    await _firestore
        .collection('doctors')
        .doc(doctorId)
        .update({'rating': rounded});
  }
}

Future<void> updateDoctorProfile(String id, String name, String specialty, String experience) async {
  await _firestore.collection('doctors').doc(id).update({
    'name': name,
    'specialty': specialty,
    'experience': experience,
  });
}

}