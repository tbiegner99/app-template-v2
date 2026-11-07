import 'package:__SLUG__/core/auth/session_datasource.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/session_test_helper.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12);
  late SessionDatasource ds;

  setUp(() {
    resetCredentialStores();
    ds = SessionDatasource(clock: () => now);
  });

  Future<void> save({String? refresh = 'r1', DateTime? expires, String userId = 'st-1'}) => ds.saveSession(
        accessToken: 'a1',
        frontToken: frontTokenExpiring(expires ?? now.add(const Duration(hours: 1))),
        supertokensUserId: userId,
        refreshToken: refresh,
      );

  group('kind', () {
    test('none when nothing is stored', () async {
      expect(await ds.kind(), CredentialKind.none);
      expect(await ds.hasCredentials(), isFalse);
    });

    test('legacy without a refresh token, full with one', () async {
      await save(refresh: null);
      expect(await ds.kind(), CredentialKind.legacy);
      expect(await ds.hasCredentials(), isTrue);
      expect(await ds.hasRefreshToken(), isFalse);

      await save();
      expect(await ds.kind(), CredentialKind.full);
      expect(await ds.hasRefreshToken(), isTrue);
    });

    test('a sign-in without a refresh token drops a stale one from before', () async {
      await save(refresh: 'old');
      await save(refresh: null);
      expect(await ds.getRefreshToken(), isNull);
    });
  });

  group('staleness', () {
    test('fresh token is not stale; within the leeway or expired is', () async {
      await save(expires: now.add(const Duration(hours: 1)));
      expect(await ds.isAccessStale(), isFalse);

      await save(expires: now.add(const Duration(minutes: 4)));
      expect(await ds.isAccessStale(), isTrue);
      expect(await ds.isAccessStale(leeway: Duration.zero), isFalse);

      await save(expires: now.subtract(const Duration(seconds: 1)));
      expect(await ds.isAccessStale(leeway: Duration.zero), isTrue);
    });

    test('a malformed or missing front token reads as stale, never throws', () async {
      await ds.saveSession(accessToken: 'a1', frontToken: '%%%not-base64%%%', supertokensUserId: 'u', refreshToken: 'r');
      expect(await ds.accessExpiresAt(), isNull);
      expect(await ds.isAccessStale(), isTrue);

      await ds.clearCredentials();
      expect(await ds.accessExpiresAt(), isNull);
      expect(await ds.isAccessStale(), isTrue);
    });

    test('a wrong device clock only changes when renewal is attempted, never the session state', () async {
      await save(expires: now.add(const Duration(hours: 1)));
      final skewed = SessionDatasource(clock: () => now.add(const Duration(days: 400)));
      expect(await skewed.isAccessStale(), isTrue);
      expect(await skewed.kind(), CredentialKind.full);
      expect(await skewed.hasRefreshToken(), isTrue);
    });
  });

  group('writes', () {
    test('an empty user id never overwrites a stored one (FR-022)', () async {
      await save(userId: 'st-1');
      await save(userId: '');
      expect(await ds.getUserId(), 'st-1');
    });

    test('compare-and-swap writes only when the refresh token is unchanged', () async {
      await save(refresh: 'r1');
      final ok = await ds.saveRenewedIfUnchanged(
        expectedRefreshToken: 'r1',
        accessToken: 'a2',
        refreshToken: 'r2',
        frontToken: 'f2',
      );
      expect(ok, isTrue);
      expect(await ds.getRefreshToken(), 'r2');
      expect(await ds.getAccessToken(), 'a2');
      expect(await ds.getUserId(), 'st-1');

      final stale = await ds.saveRenewedIfUnchanged(
        expectedRefreshToken: 'r1',
        accessToken: 'a3',
        refreshToken: 'r3',
        frontToken: 'f3',
      );
      expect(stale, isFalse);
      expect(await ds.getRefreshToken(), 'r2');
    });

    test('compare-and-swap after credentials were cleared writes nothing', () async {
      await save(refresh: 'r1');
      await ds.clearCredentials();
      final ok = await ds.saveRenewedIfUnchanged(
        expectedRefreshToken: 'r1',
        accessToken: 'a2',
        refreshToken: 'r2',
        frontToken: 'f2',
      );
      expect(ok, isFalse);
      expect(await ds.hasCredentials(), isFalse);
    });

    test('clearCredentials removes all four values', () async {
      await save();
      await ds.clearCredentials();
      expect(await ds.getAccessToken(), isNull);
      expect(await ds.getRefreshToken(), isNull);
      expect(await ds.getFrontToken(), isNull);
      expect(await ds.getUserId(), isNull);
    });
  });

  group('legacy migration', () {
    test('copies the three old keys to secure storage, deletes them, yields a legacy session', () async {
      resetCredentialStores(prefs: {
        'auth.access_token': 'old-a',
        'auth.front_token': 'old-f',
        'auth.supertokens_user_id': 'old-u',
      });
      await ds.migrateLegacyIfNeeded();

      expect(await ds.getAccessToken(), 'old-a');
      expect(await ds.getFrontToken(), 'old-f');
      expect(await ds.getUserId(), 'old-u');
      expect(await ds.kind(), CredentialKind.legacy);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth.access_token'), isNull);
      expect(prefs.getString('auth.front_token'), isNull);
      expect(prefs.getString('auth.supertokens_user_id'), isNull);
    });

    test('is idempotent and never overwrites newer secure-storage credentials', () async {
      resetCredentialStores(prefs: {'auth.access_token': 'old-a', 'auth.front_token': 'old-f'});
      await ds.migrateLegacyIfNeeded();
      await save(refresh: 'r1');
      await ds.migrateLegacyIfNeeded();
      expect(await ds.getRefreshToken(), 'r1');
      expect(await ds.getAccessToken(), 'a1');
    });

    test('is a no-op when nothing was stored', () async {
      await ds.migrateLegacyIfNeeded();
      expect(await ds.hasCredentials(), isFalse);
    });

    test('does not touch secure storage when the old keys are gone', () async {
      FlutterSecureStorage.setMockInitialValues({'auth.access_token': 'keep'});
      await ds.migrateLegacyIfNeeded();
      expect(await ds.getAccessToken(), 'keep');
    });
  });
}
