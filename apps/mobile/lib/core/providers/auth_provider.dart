import 'package:flutter/foundation.dart';
import 'package:smart_grocery_ai/core/models/user.dart';
import 'package:smart_grocery_ai/core/services/auth_service.dart';
import 'package:smart_grocery_ai/core/services/storage_service.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final _authService = AuthService.instance;
  final _storage = StorageService.instance;

  AuthStatus _status = AuthStatus.unknown;
  AuthSession? _session;
  String? _errorMessage;
  bool _loading = false;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  AppUser? get user => _session?.user;
  String? get errorMessage => _errorMessage;
  bool get loading => _loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isUnknown => _status == AuthStatus.unknown;

  // ─── App startup: restore persisted session ────────────────────────────

  Future<void> initialize() async {
    final restored = await _authService.restoreSession();
    if (restored != null) {
      _session = restored;
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ─── Signup ────────────────────────────────────────────────────────────

  /// Returns 'otp_required' if OTP was sent, 'logged_in' if instantly authenticated.
  Future<String> signupRequestOtp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading(true);
    final result = await _authService.signupRequestOtp(
      email: email,
      password: password,
      fullName: fullName,
    );
    _setLoading(false);
    if (result.success) {
      _clearError();
      if (result.data is AuthSession) {
        _session = result.data;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return 'logged_in';
      }
      return 'otp_required';
    }
    _setError(result.error ?? 'Failed to send verification code');
    return 'error';
  }

  Future<bool> signupVerifyOtp({
    required String email,
    required String otp,
  }) async {
    _setLoading(true);
    final result = await _authService.signupVerifyOtp(email: email, otp: otp);
    _setLoading(false);
    if (result.success) {
      _session = result.data;
      _status = AuthStatus.authenticated;
      _clearError();
      notifyListeners();
      return true;
    }
    _setError(result.error ?? 'Invalid verification code');
    return false;
  }

  // ─── Login ─────────────────────────────────────────────────────────────

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await _authService.login(email: email, password: password);
    _setLoading(false);
    if (result.success) {
      _session = result.data;
      _status = AuthStatus.authenticated;
      _clearError();
      notifyListeners();
      return true;
    }
    _setError(result.error ?? 'Login failed');
    return false;
  }

  // ─── Forgot / Reset password ────────────────────────────────────────────

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    final result = await _authService.forgotPassword(email);
    _setLoading(false);
    if (result.success) {
      _clearError();
      return true;
    }
    _setError(result.error ?? 'Failed to send reset code');
    return false;
  }

  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _setLoading(true);
    final result = await _authService.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
    _setLoading(false);
    if (result.success) {
      _clearError();
      return true;
    }
    _setError(result.error ?? 'Failed to reset password');
    return false;
  }

  // ─── Sign out ───────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _authService.signOut();
    _session = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ─── Update display name (persisted locally) ────────────────────────────

  Future<void> updateDisplayName(String name) async {
    if (_session == null) return;
    await _storage.saveString(AppConstants.keyUserName, name);
    _session = AuthSession(
      accessToken: _session!.accessToken,
      refreshToken: _session!.refreshToken,
      user: _session!.user.copyWith(fullName: name),
    );
    await _storage.saveJson(AppConstants.keyUser, _session!.user.toJson());
    notifyListeners();
  }

  // ─── Private helpers ────────────────────────────────────────────────────

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
