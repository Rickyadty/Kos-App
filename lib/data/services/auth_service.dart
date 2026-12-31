import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import 'api_exception.dart';

class AuthService {
  AuthService({required this.client});

  final SupabaseClient client;

  User? get currentAuthUser => client.auth.currentUser;

  Future<UserModel?> getCurrentUserProfile() async {
    final user = client.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        return UserModel.fromJson(data);
      }
    } catch (_) {
      // Fallback to auth metadata if profile query fails temporarily
    }

    final meta = user.userMetadata ?? const <String, dynamic>{};
    final email = user.email ?? '';
    final fallbackName = email.contains('@') ? email.split('@').first : 'User';
    return UserModel(
      id: user.id,
      name: (meta['name'] as String?)?.trim().isNotEmpty == true
          ? (meta['name'] as String).trim()
          : fallbackName,
      email: email,
      role: (meta['role'] as String?) == 'pemilik' ? 'pemilik' : 'admin',
    );
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final profile = await getCurrentUserProfile();
      if (profile == null) {
        throw const ApiException(message: 'Profil pengguna tidak ditemukan.');
      }
      return profile;
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<({UserModel? user, bool needsEmailConfirmation})> register({
    required String name,
    required String email,
    required String password,
    String role = 'admin',
  }) async {
    try {
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'name': name.trim(),
          'role': role == 'pemilik' ? 'pemilik' : 'admin',
        },
      );

      if (res.session == null || res.user == null) {
        return (user: null, needsEmailConfirmation: true);
      }

      // Ensure profile row exists (trigger should handle it; upsert as safety net)
      try {
        await client.from('profiles').upsert({
          'id': res.user!.id,
          'name': name.trim(),
          'email': email.trim(),
          'role': role == 'pemilik' ? 'pemilik' : 'admin',
        });
      } catch (_) {
        // Trigger already created it or RLS handled it
      }

      final profile = await getCurrentUserProfile();
      return (user: profile, needsEmailConfirmation: false);
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> logout() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<UserModel> updateProfileName({required String name}) async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const ApiException(message: 'Sesi login tidak valid.');
    }

    try {
      final trimmed = name.trim();
      await client
          .from('profiles')
          .update({'name': trimmed})
          .eq('id', user.id);

      await client.auth.updateUser(
        UserAttributes(data: {'name': trimmed}),
      );

      final updated = await getCurrentUserProfile();
      if (updated == null) {
        throw const ApiException(message: 'Gagal memuat ulang profil.');
      }
      return updated;
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> changePassword({required String newPassword}) async {
    try {
      await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      throw ApiException.fromSupabase(e);
    }
  }
}
