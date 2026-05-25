import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static String get url => dotenv.env['SUPABASE_URL'] ?? '';
  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static bool get demoMode {
    final value = dotenv.env['DEMO_MODE']?.toLowerCase();
    return value == 'true' || url.isEmpty || anonKey.contains('tu-');
  }

  static bool get isConfigured =>
      url.isNotEmpty && anonKey.isNotEmpty && !anonKey.contains('tu-');
}
