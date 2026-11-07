import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A front-token value whose `ate` (access-token expiry) is [expiresAt].
String frontTokenExpiring(DateTime expiresAt) {
  final payload = {'uid': 'u1', 'ate': expiresAt.millisecondsSinceEpoch};
  return base64Url.encode(utf8.encode(jsonEncode(payload)));
}

/// Resets both credential stores to empty (or to [secure]/[prefs]).
void resetCredentialStores({Map<String, String> secure = const {}, Map<String, Object> prefs = const {}}) {
  FlutterSecureStorage.setMockInitialValues(Map.of(secure));
  SharedPreferences.setMockInitialValues(Map.of(prefs));
}
