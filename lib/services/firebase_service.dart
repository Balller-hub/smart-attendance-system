// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Auth
  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> loginWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Firestore Collections
  CollectionReference get studentsCollection =>
      _firestore.collection('students');
  CollectionReference get sessionsCollection =>
      _firestore.collection('sessions');
  CollectionReference get attendanceRecords =>
      _firestore.collection('attendance_records');
}
