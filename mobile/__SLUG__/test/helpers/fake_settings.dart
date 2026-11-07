import 'package:__SLUG__/core/db/database_client.dart';
import 'package:__SLUG__/datasources/app_settings_datasource.dart';

/// In-memory stand-in for [AppSettingsDatasource], for tests that need the
/// settings store but no database.
class FakeSettings extends AppSettingsDatasource {
  final Map<String, String> _store = {};
  FakeSettings() : super(DatabaseClient());
  @override
  Future<String?> get(String key) async => _store[key];
  @override
  Future<void> set(String key, String value) async => _store[key] = value;
  @override
  Future<void> remove(String key) async => _store.remove(key);
}
