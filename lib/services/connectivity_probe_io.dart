import 'dart:async';
import 'dart:io';

/// Lightweight zero-dependency DNS reachability check for Android/iOS/Desktop.
Future<bool> hasInternetReachability() async {
  try {
    final result = await InternetAddress.lookup(
      'zeropjxksxjpdgfddxiq.supabase.co',
    ).timeout(const Duration(seconds: 2));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}
