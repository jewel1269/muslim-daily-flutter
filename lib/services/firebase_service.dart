import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/user_model.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Users collection
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  // Current user
  User? get currentUser => _auth.currentUser;

  // Auth stream
  Stream<User?> get authStateStream => _auth.authStateChanges();

  // Create user document in Firestore
  Future<void> createUserDocument(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, uid);
  }

  // Update user data
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }

  // Update prayer streak
  Future<void> updatePrayerStreak(String uid, int streak) async {
    await _users.doc(uid).update({'prayerStreak': streak});
  }

  // Sign in with email and password
  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Register with email and password
  Future<UserCredential> registerWithEmail(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  // Sign out
  Future<void> signOut() => _auth.signOut();

  // Update display name
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }

  // Reset password
  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }
}
