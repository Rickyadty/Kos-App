import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zkhlthoxdghopowrvbun.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_E7vgT2KSb65XcgYmrq2_vw_p3uJowkm',
  );

  static const String roomsBucket = 'rooms';

  static String? resolveRoomImageUrl(SupabaseClient client, String? gambar) {
    if (gambar == null || gambar.trim().isEmpty) return null;
    final trimmed = gambar.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return client.storage.from(roomsBucket).getPublicUrl(trimmed);
  }
}
