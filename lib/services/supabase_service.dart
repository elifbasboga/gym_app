import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
	static bool _initialized = false;

	static Future<void> ensureInitialized() async {
		if (_initialized) return;
		final url = const String.fromEnvironment('S_SUPABASE_URL');
		final anonKey = const String.fromEnvironment('S_SUPABASE_ANON_KEY');
		if (url.isEmpty || anonKey.isEmpty) {
			throw StateError('Supabase URL/ANON KEY eksik. --dart-define ile geçin.');
		}
		await Supabase.initialize(url: url, anonKey: anonKey);
		_initialized = true;
	}

	static SupabaseClient get client => Supabase.instance.client;
}

