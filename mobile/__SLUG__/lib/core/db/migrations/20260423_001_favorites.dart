import '../app_migration.dart';

AppMigration migration20260423001Favorites() => AppMigration(
      version: 2,
      migrate: (db) async {
        await db.execute('''
          CREATE TABLE favorites (
            route         TEXT NOT NULL PRIMARY KEY,
            name          TEXT NOT NULL,
            date_created  TEXT NOT NULL,
            last_modified TEXT NOT NULL
          )
        ''');
      },
    );
