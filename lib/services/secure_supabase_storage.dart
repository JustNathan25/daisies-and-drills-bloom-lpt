import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Encrypted [LocalStorage] implementation for Supabase Auth sessions.
/// Stores access & refresh tokens in Android Keystore (EncryptedSharedPreferences)
/// and iOS Keychain instead of plaintext SharedPreferences.
class SecureSupabaseLocalStorage extends LocalStorage {
  SecureSupabaseLocalStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String _persistKey = 'bloom_lpt_supabase_session_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {
    // No-op: FlutterSecureStorage initializes lazily per platform.
  }

  @override
  Future<bool> hasAccessToken() async {
    try {
      final token = await _storage.read(key: _persistKey);
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> accessToken() async {
    try {
      return await _storage.read(key: _persistKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    try {
      await _storage.write(key: _persistKey, value: persistSessionString);
    } catch (e) {
      if (!kReleaseMode) {
        debugPrint('[BLOOM_WARN][SECURE_STORAGE] persistSession skipped: $e');
      }
    }
  }

  @override
  Future<void> removePersistedSession() async {
    try {
      await _storage.delete(key: _persistKey);
    } catch (e) {
      if (!kReleaseMode) {
        debugPrint(
          '[BLOOM_WARN][SECURE_STORAGE] removePersistedSession skipped: $e',
        );
      }
    }
  }
}
