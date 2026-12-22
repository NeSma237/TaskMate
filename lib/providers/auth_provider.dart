import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_task_service.dart';

class AuthProvider extends ChangeNotifier {
  final bool firebaseReady;
  FirebaseAuthService? _authService;
  FirestoreTaskService? _taskService;
  StreamSubscription<User?>? _authSub;

  User? _firebaseUser;
  bool _isDemoMode = false;
  String _demoDisplayName = 'Nesma';
  String _demoEmail = 'demo@taskmate.app';
  bool _isBusy = false;
  String? _errorMessage;

  AuthProvider({required this.firebaseReady}) {
    if (firebaseReady) {
      _authService = FirebaseAuthService();
      _taskService = FirestoreTaskService();
      _firebaseUser = _authService!.currentUser;
      _authSub = _authService!.authStateChanges().listen((user) {
        _firebaseUser = user;
        notifyListeners();
      });
    }
  }

  bool get isAuthenticated => _firebaseUser != null || _isDemoMode;
  bool get isDemoMode => _isDemoMode;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  String get userId => _firebaseUser?.uid ?? 'demo-user';
  String get displayName =>
      _firebaseUser?.displayName?.isNotEmpty == true
          ? _firebaseUser!.displayName!
          : _demoDisplayName;
  String get email => _firebaseUser?.email ?? _demoEmail;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void enterDemoMode({String name = 'Student Demo'}) {
    _isDemoMode = true;
    _demoDisplayName = name;
    _demoEmail = 'demo@taskmate.app';
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    if (!firebaseReady || _authService == null) {
      _errorMessage =
          'Firebase is not configured yet. Run "flutterfire configure" or tap Continue in Demo Mode.';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    notifyListeners();
    try {
      await _authService!.signInWithEmail(email: email, password: password);
      _isDemoMode = false;
      return true;
    } catch (e) {
      _errorMessage = FirebaseAuthService.friendlyError(e);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    if (!firebaseReady || _authService == null || _taskService == null) {
      _errorMessage =
          'Firebase is not configured yet. Run "flutterfire configure" or tap Continue in Demo Mode.';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    notifyListeners();
    try {
      final cred = await _authService!.signUpWithEmail(
        name: name,
        email: email,
        password: password,
      );
      if (cred.user != null) {
        await _taskService!.ensureUserProfile(
          uid: cred.user!.uid,
          displayName: name.trim(),
          email: email.trim(),
        );
      }
      _isDemoMode = false;
      return true;
    } catch (e) {
      _errorMessage = FirebaseAuthService.friendlyError(e);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _errorMessage = null;
    if (!firebaseReady || _authService == null) {
      _errorMessage = 'Password reset requires a configured Firebase project.';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    notifyListeners();
    try {
      await _authService!.sendPasswordReset(email);
      return true;
    } catch (e) {
      _errorMessage = FirebaseAuthService.friendlyError(e);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _errorMessage = null;
    if (_isDemoMode) {
      _isDemoMode = false;
      notifyListeners();
      return;
    }
    if (firebaseReady && _authService != null) {
      await _authService!.signOut();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
