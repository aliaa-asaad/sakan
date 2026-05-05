import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/app_config.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firestore
        .collection(AppConfig.usersCollection)
        .doc(uid)
        .get();
    return doc.data();
  }

  Future<String> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    final uid = cred.user!.uid;
    final data = await getUserData(uid);
    return data?['role'] ?? AppConfig.userRole;
  }

  Future<void> signOut() => _auth.signOut();

  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final data = await getUserData(user.uid);
    return data?['role'] == AppConfig.adminRole;
  }
}
