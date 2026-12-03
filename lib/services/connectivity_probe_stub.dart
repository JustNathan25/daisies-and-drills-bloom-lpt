/// Web/non-IO fallback: assumes online until a network request fails.
Future<bool> hasInternetReachability() async => true;
