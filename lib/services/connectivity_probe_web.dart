import 'dart:js_interop';

@JS('navigator.onLine')
external bool? get _navigatorOnLine;

/// Web reachability check using the browser's live `navigator.onLine` status.
Future<bool> hasInternetReachability() async {
  try {
    return _navigatorOnLine ?? true;
  } catch (_) {
    return true;
  }
}
