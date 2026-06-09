import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitializing = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitializing => _isInitializing;

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.registerWithEmail(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
      );

      if (success) {
        _currentUser = await _authService.getCurrentUserModel();
      } else {
        _errorMessage = 'Pendaftaran gagal';
      }

      return success;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Pendaftaran gagal. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.loginWithEmail(
        email: email,
        password: password,
      );

      if (success) {
        _currentUser = await _authService.getCurrentUserModel();
      } else {
        _errorMessage = 'Email atau password salah';
      }

      return success;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Login gagal. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.loginWithGoogle();

      if (success) {
        _currentUser = await _authService.getCurrentUserModel();
      } else {
        _errorMessage = 'Login dengan Google gagal';
      }

      return success;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Login dengan Google gagal. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _authService.resetPassword(email);
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Reset password gagal. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.logout();
      if (success) {
        _currentUser = null;
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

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

  void checkAuthStatus() async {
    try {
      _currentUser = await _authService.getCurrentUserModel();
    } catch (e) {
      _currentUser = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
    
    _authService.authStateChanges().listen((user) {
      if (user != null) {
        _getAndSetCurrentUser();
      } else {
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  Future<void> _getAndSetCurrentUser() async {
    _currentUser = await _authService.getCurrentUserModel();
    notifyListeners();
  }

  Future<void> refreshUserData() async {
    try {
      _currentUser = await _authService.getCurrentUserModel();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
