import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../config/constants.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  GoogleSignIn? _googleSignIn;
  final Logger _logger = Logger();

  GoogleSignIn _getGoogleSignIn() {
    _googleSignIn ??= GoogleSignIn(
      scopes: ['email', 'profile'],
    );
    return _googleSignIn!;
  }

  AuthService();

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Gunakan email lain atau login.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'operation-not-allowed':
        return 'Operasi ini tidak diizinkan.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
        return 'Email tidak ditemukan. Silakan daftar terlebih dahulu.';
      case 'wrong-password':
        return 'Password salah. Coba lagi.';
      case 'account-exists-with-different-credential':
        return 'Email sudah terdaftar dengan metode login berbeda.';
      case 'invalid-credential':
        return 'Kredensial tidak valid.';
      case 'network-request-failed':
        return 'Gagal menghubungkan ke server. Periksa koneksi internet Anda.';
      default:
        return 'Terjadi kesalahan: ${e.message ?? "Coba lagi"}';
    }
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        role: role,
        photoUrl: '',
        totalPoints: 0,
        rank: 0,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
        isActive: true,
        groupIds: [],
        competitionIds: [],
      );

      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userCredential.user!.uid)
          .set(user.toJson());

      _logger.i('User registered successfully: ${userCredential.user!.uid}');
      return true;
    } on FirebaseAuthException catch (e) {
      final errorMessage = _getAuthErrorMessage(e);
      _logger.e('Error registering user: $errorMessage');
      throw AuthException(errorMessage);
    } catch (e) {
      _logger.e('Error registering user: $e');
      throw AuthException('Pendaftaran gagal. Coba lagi.');
    }
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userCredential.user!.uid)
          .update({'lastLogin': Timestamp.now()});

      _logger.i('User logged in: ${userCredential.user!.uid}');
      return true;
    } on FirebaseAuthException catch (e) {
      final errorMessage = _getAuthErrorMessage(e);
      _logger.e('Error logging in: $errorMessage');
      throw AuthException(errorMessage);
    } catch (e) {
      _logger.e('Error logging in: $e');
      throw AuthException('Login gagal. Coba lagi.');
    }
  }

  Future<bool> loginWithGoogle() async {
    if (kIsWeb) {
      _logger.w('Google Sign-In is not supported on web platform. Use Email/Password login instead.');
      return false;
    }

    try {
      GoogleSignIn googleSignIn;
      try {
        googleSignIn = _getGoogleSignIn();
      } catch (e) {
        _logger.e('Google Sign-In not available: $e');
        return false;
      }

      GoogleSignInAccount? googleUser;
      try {
        googleUser = await googleSignIn.signIn();
      } catch (e) {
        _logger.e('Google Sign-In error: $e');
        return false;
      }

      if (googleUser == null) {
        _logger.w('Google Sign-In cancelled by user');
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user!;

      final userDoc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          fullName: user.displayName ?? '',
          role: 'student',
          photoUrl: user.photoURL ?? '',
          totalPoints: 0,
          rank: 0,
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          isActive: true,
          groupIds: [],
          competitionIds: [],
        );

        await _firestore
            .collection(FirebaseCollections.users)
            .doc(user.uid)
            .set(newUser.toJson());
      } else {
        await _firestore
            .collection(FirebaseCollections.users)
            .doc(user.uid)
            .update({'lastLogin': Timestamp.now()});
      }

      _logger.i('User logged in with Google: ${user.uid}');
      return true;
    } catch (e) {
      _logger.e('Error logging in with Google: $e');
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      _logger.i('Password reset email sent: $email');
      return true;
    } catch (e) {
      _logger.e('Error sending password reset email: $e');
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      await _firebaseAuth.signOut();
      if (_googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      _logger.i('User logged out');
      return true;
    } catch (e) {
      _logger.e('Error logging out: $e');
      return false;
    }
  }

  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  Future<UserModel?> getCurrentUserModel() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        return UserModel.fromJson(userDoc.data()!);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting current user model: $e');
      return null;
    }
  }

  Stream<User?> authStateChanges() {
    return _firebaseAuth.authStateChanges();
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return false;

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      _logger.i('Password changed for user: ${user.uid}');
      return true;
    } catch (e) {
      _logger.e('Error changing password: $e');
      return false;
    }
  }

  Future<bool> updateUserProfile({
    String? fullName,
    String? photoURL,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return false;

      if (fullName != null) {
        await user.updateDisplayName(fullName);
      }

      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }

      await user.reload();

      _logger.i('User profile updated: ${user.uid}');
      return true;
    } catch (e) {
      _logger.e('Error updating user profile: $e');
      return false;
    }
  }

  bool isUserLoggedIn() {
    return _firebaseAuth.currentUser != null;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      _logger.i('Password reset email sent to: $email');
    } catch (e) {
      _logger.e('Error sending password reset email: $e');
      rethrow;
    }
  }

  Future<bool> updateUserPoints({
    required String userId,
    required int points,
  }) async {
    try {
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .update({
            'totalPoints': FieldValue.increment(points),
          });

      _logger.i('User points updated: $userId, added: $points points');
      return true;
    } catch (e) {
      _logger.e('Error updating user points: $e');
      return false;
    }
  }

  Future<List<UserModel>> getAllStudents() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.users)
          .where('role', isEqualTo: 'student')
          .get();

      final students = snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();

      _logger.i('Retrieved ${students.length} students');
      return students;
    } catch (e) {
      _logger.e('Error retrieving students: $e');
      return [];
    }
  }
}
