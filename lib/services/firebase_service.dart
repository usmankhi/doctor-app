import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ========== AUTH ==========

  // Signup
  Future<User?> signup(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // User Firestore mein save karo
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

  // Login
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

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Current User
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // User role check
  Future<String> getUserRole(String uid) async {
    DocumentSnapshot doc =
        await _firestore.collection('users').doc(uid).get();
    return doc['role'] ?? 'user';
  }

  // ========== DOCTORS ==========

  // Doctors list
  Stream<List<Doctor>> getDoctors() {
    return _firestore.collection('doctors').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Doctor.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Doctor add karo (admin)
  Future<void> addDoctor(Doctor doctor) async {
    await _firestore.collection('doctors').add(doctor.toMap());
  }

  // Doctor delete karo (admin)
  Future<void> deleteDoctor(String id) async {
    await _firestore.collection('doctors').doc(id).delete();
  }

  // ========== APPOINTMENTS ==========

  // Appointment book karo
  Future<void> bookAppointment(Appointment appointment) async {
    await _firestore.collection('appointments').add(appointment.toMap());
  }

  // User ki appointments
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

  // Admin — sari appointments
  Stream<List<Appointment>> getAllAppointments() {
    return _firestore.collection('appointments').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Appointment status update karo (admin)
  Future<void> updateAppointmentStatus(String id, String status) async {
    await _firestore
        .collection('appointments')
        .doc(id)
        .update({'status': status});
  }
}