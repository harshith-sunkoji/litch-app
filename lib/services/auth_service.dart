// services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Sign in with email and password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Check if user is admin
      bool isAdmin = await _checkIfAdmin(result.user!.uid);
      
      if (!isAdmin) {
        await _auth.signOut();
        throw Exception('Access denied. Admin privileges required.');
      }
      
      // Update last login time
      await _firestore.collection('mainDocs').doc(result.user!.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
      
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Check if user has admin privileges
  Future<bool> _checkIfAdmin(String uid) async {
    try {
      DocumentSnapshot adminDoc = await _firestore.collection('mainDocs').doc(uid).get();
      return adminDoc.exists;
    } catch (e) {
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}