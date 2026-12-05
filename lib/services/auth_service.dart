import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nan_resan/models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isApproved => _currentUser?.approved ?? false;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data()!, firebaseUser.uid);
      } else {
        // User exists in Auth but not in Firestore - treat as not logged in properly
        _currentUser = null;
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      _currentUser = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Register a new resident (requires admin approval later)
  Future<String?> register({
    required String name,
    required String phone,
    required String roomNumber,
    required String password,
  }) async {
    try {
      // Use phone as email-like identifier for simplicity (or real phone auth)
      final email = '$phone@nanresan.local';
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        id: credential.user!.uid,
        name: name,
        phone: phone,
        roomNumber: roomNumber,
        role: 'customer',
        approved: false, // Must be approved by admin
      );

      await _firestore.collection('users').doc(user.id).set(user.toMap());
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'این شماره قبلاً ثبت شده است';
      }
      return e.message ?? 'خطا در ثبت‌نام';
    } catch (e) {
      return 'خطای ناشناخته: $e';
    }
  }

  /// Login with phone + password
  Future<String?> login({
    required String phone,
    required String password,
  }) async {
    try {
      final email = '$phone@nanresan.local';
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // _onAuthStateChanged will load the user
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        return 'شماره یا رمز عبور اشتباه است';
      }
      return e.message ?? 'خطا در ورود';
    } catch (e) {
      return 'خطای ناشناخته';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  /// Admin: approve a user
  Future<void> approveUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({'approved': true});
  }

  /// Admin: get all users
  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Create initial admin (call once)
  Future<String?> createAdmin({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final email = '$phone@nanresan.local';
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        id: credential.user!.uid,
        name: name,
        phone: phone,
        roomNumber: 'ADMIN',
        role: 'admin',
        approved: true,
      );

      await _firestore.collection('users').doc(user.id).set(user.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
