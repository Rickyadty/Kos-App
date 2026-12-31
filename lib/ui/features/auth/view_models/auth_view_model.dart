import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../data/models/user_model.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this.authService});

  final AuthService authService;

  UserModel? _user;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _generalError;
  String? _infoMessage;
  StreamSubscription<AuthState>? _authSub;

  UserModel? get user => _user;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null && authService.currentAuthUser != null;
  String? get generalError => _generalError;
  String? get infoMessage => _infoMessage;

  Future<void> initAuth() async {
    _isInitializing = true;
    notifyListeners();

    _authSub?.cancel();
    _authSub = authService.client.auth.onAuthStateChange.listen((data) async {
      if (data.event == AuthChangeEvent.signedOut) {
        _user = null;
        notifyListeners();
      } else if (data.event == AuthChangeEvent.signedIn ||
          data.event == AuthChangeEvent.tokenRefreshed) {
        final profile = await authService.getCurrentUserProfile();
        if (profile != null) {
          _user = profile;
          notifyListeners();
        }
      }
    });

    try {
      _user = await authService.getCurrentUserProfile();
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _generalError = null;
    _infoMessage = null;
    notifyListeners();

    try {
      _user = await authService.login(
        email: email.trim(),
        password: password,
      );
      return true;
    } on ApiException catch (e) {
      _generalError = e.message;
      return false;
    } catch (_) {
      _generalError = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<({bool success, bool needsEmailConfirmation})> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _generalError = null;
    _infoMessage = null;
    notifyListeners();

    try {
      final result = await authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      if (result.needsEmailConfirmation) {
        _infoMessage =
            'Akun berhasil dibuat! Silakan cek email Anda untuk konfirmasi sebelum masuk.';
        return (success: true, needsEmailConfirmation: true);
      }
      _user = result.user;
      return (success: true, needsEmailConfirmation: false);
    } on ApiException catch (e) {
      _generalError = e.message;
      return (success: false, needsEmailConfirmation: false);
    } catch (_) {
      _generalError = 'Gagal mendaftarkan akun. Coba lagi.';
      return (success: false, needsEmailConfirmation: false);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await authService.logout();
    } catch (_) {
      // Ignore network errors on sign out
    } finally {
      _user = null;
      _generalError = null;
      _infoMessage = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> updateProfileName(String name) async {
    final updated = await authService.updateProfileName(name: name);
    _user = updated;
    notifyListeners();
    return updated;
  }

  Future<void> changePassword(String newPassword) =>
      authService.changePassword(newPassword: newPassword);

  Future<void> sendPasswordResetEmail(String email) =>
      authService.sendPasswordResetEmail(email: email);

  void clearMessages() {
    if (_generalError != null || _infoMessage != null) {
      _generalError = null;
      _infoMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
