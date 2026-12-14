import 'package:supabase_flutter/supabase_flutter.dart';

/// Akses langsung ke Supabase Client; repository yang memetakan ke Model.
class SupabaseDbProvider {
  SupabaseClient get client => Supabase.instance.client;
}
