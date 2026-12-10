import 'package:smart_grocery_ai/core/models/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AppUser;
import 'package:smart_grocery_ai/core/utils/constants.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _api = ApiService.instance;
  final _storage = StorageService.instance;
  final _supabaseAuth = Supabase.instance.client.auth;

  // ─── Signup ───────────────────────────────────────────────────────────────

  Future<ApiResult<dynamic>> signupRequestOtp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _supabaseAuth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {'full_name': fullName.trim()},
      );
      if (response.session != null && response.user != null) {
        // Email confirmations are disabled in Supabase! Instantly logged in.
        final session = _buildSession(response.session!, response.user!);
        await _persistSession(session);
        return ApiResult.ok(session); // Return the session
      }
      return ApiResult.ok('Verification email sent to $email');
    } on AuthException catch (e) {
      return ApiResult.err(e.message);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  /// Step 2: verify OTP and create account.
  Future<ApiResult<AuthSession>> signupVerifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _supabaseAuth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: otp,
        type: OtpType.signup,
      );
      if (response.session != null && response.user != null) {
        final session = _buildSession(response.session!, response.user!);
        await _persistSession(session);
        return ApiResult.ok(session);
      }
      return ApiResult.err('Verification failed or session is null.');
    } on AuthException catch (e) {
      return ApiResult.err(e.message);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<ApiResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseAuth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      
      if (response.session != null && response.user != null) {
        final session = _buildSession(response.session!, response.user!);
        await _persistSession(session);
        return ApiResult.ok(session);
      }
      return ApiResult.err('Login failed, no session returned.');
    } on AuthException catch (e) {
      return ApiResult.err(e.message);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  // ─── Forgot / Reset password ──────────────────────────────────────────────

  Future<ApiResult<String>> forgotPassword(String email) async {
    try {
      await _supabaseAuth.resetPasswordForEmail(
        email.trim().toLowerCase(),
      );
      return ApiResult.ok('Reset code sent to $email');
    } on AuthException catch (e) {
      return ApiResult.err(e.message);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  Future<ApiResult<String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await _supabaseAuth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: otp,
        type: OtpType.recovery,
      );
      await _supabaseAuth.updateUser(UserAttributes(password: newPassword));
      return ApiResult.ok('Password reset successfully');
    } on AuthException catch (e) {
      return ApiResult.err(e.message);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  // ─── Sign out ─────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    try {
      await _supabaseAuth.signOut();
    } catch (_) {}
    
    _api.setToken(null);
    await _storage.clearTokens();
    await _storage.remove(AppConstants.keyUser);
    await _storage.remove(AppConstants.keyCart);
  }

  // ─── Restore session on app start ─────────────────────────────────────────

  Future<AuthSession?> restoreSession() async {
    // Let Supabase handle the real JWT state.
    final currentSession = _supabaseAuth.currentSession;
    final currentUser = _supabaseAuth.currentUser;
    
    if (currentSession != null && currentUser != null) {
      final session = _buildSession(currentSession, currentUser);
      await _persistSession(session);
      return session;
    }
    
    // Cleanup if invalid session
    await signOut();
    return null;
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  AuthSession _buildSession(Session supaSession, User supaUser) {
    final meta = supaUser.userMetadata ?? {};
    final isSuperAdmin = supaUser.email?.toLowerCase() == 'sai17042004@gmail.com';
    
    return AuthSession(
      accessToken: supaSession.accessToken,
      refreshToken: supaSession.refreshToken,
      user: AppUser(
        id: supaUser.id,
        email: supaUser.email ?? '',
        fullName: meta['full_name'] as String? ?? supaUser.email?.split('@').first ?? 'User',
        role: isSuperAdmin ? 'admin' : 'user',
      ),
    );
  }

  Future<void> _persistSession(AuthSession session) async {
    _api.setToken(session.accessToken);
    await _storage.saveToken(session.accessToken);
    if (session.refreshToken != null) {
      await _storage.saveRefreshToken(session.refreshToken!);
    }
    await _storage.saveJson(AppConstants.keyUser, session.user.toJson());
  }
}

