import 'package:sqflite/sqflite.dart';
export 'package:sqflite/sqflite.dart' show ConflictAlgorithm;
import 'package:path/path.dart';
import 'app_migration.dart';
import 'migration_runner.dart';
import '../logger.dart';

const _log = __SLUG_UPPER__Logger('DatabaseClient');

class DatabaseClient {
  Database? _db;

  Future<void> open(String name, List<AppMigration> migrations) async {
    final runner = MigrationRunner(migrations);
    final path = join(await getDatabasesPath(), name);
    final targetVersion = migrations.isEmpty
        ? 1
        : migrations.map((m) => m.version).reduce((a, b) => a > b ? a : b);

    _db = await openDatabase(
      path,
      version: targetVersion,
      onCreate: (db, version) => runner.run(db, 0, version),
      onUpgrade: (db, oldVersion, newVersion) =>
          runner.run(db, oldVersion, newVersion),
    );

    _log.info('Database ready at version $targetVersion');
  }

  Database get _database {
    final db = _db;
    if (db == null) throw StateError('DatabaseClient has not been opened.');
    return db;
  }

  /// Logs the query/statement and its parameters at `debug` before running
  /// [fn], then logs a generic completion summary (timing + result, via
  /// [describeResult]) at `info` — the detail a developer needs to see what
  /// ran lives at debug, while the fact that *something* ran and how it
  /// went is visible even at default/production verbosity.
  Future<R> _timed<R>(
    String op,
    String details,
    Future<R> Function() fn, {
    required String Function(R) describeResult,
  }) async {
    _log.debug('$op: $details');
    final sw = Stopwatch()..start();
    final result = await fn();
    _log.info('$op completed in ${sw.elapsedMilliseconds}ms: ${describeResult(result)}');
    return result;
  }

  /// SQL keyword for a conflict-resolution clause, e.g. `OR REPLACE`.
  static String _conflictClause(ConflictAlgorithm? algorithm) =>
      algorithm == null ? '' : ' OR ${algorithm.name.toUpperCase()}';

  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) {
    final sql = StringBuffer('SELECT ')
      ..write(distinct == true ? 'DISTINCT ' : '')
      ..write(columns == null || columns.isEmpty ? '*' : columns.join(', '))
      ..write(' FROM $table')
      ..write(where == null ? '' : ' WHERE $where')
      ..write(groupBy == null ? '' : ' GROUP BY $groupBy')
      ..write(having == null ? '' : ' HAVING $having')
      ..write(orderBy == null ? '' : ' ORDER BY $orderBy')
      ..write(limit == null ? '' : ' LIMIT $limit')
      ..write(offset == null ? '' : ' OFFSET $offset');
    return _timed(
      'query($table)',
      'sql=$sql args=$whereArgs',
      () => _database.query(
        table,
        distinct: distinct,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        groupBy: groupBy,
        having: having,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
      ),
      describeResult: (rows) => 'rows=${rows.length}',
    );
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm? conflictAlgorithm,
  }) {
    final columns = values.keys.join(', ');
    final placeholders = List.filled(values.length, '?').join(', ');
    final sql = 'INSERT${_conflictClause(conflictAlgorithm)} INTO $table ($columns) VALUES ($placeholders)';
    return _timed(
      'insert($table)',
      'sql=$sql args=${values.values.toList()}',
      () => _database.insert(table, values, conflictAlgorithm: conflictAlgorithm),
      describeResult: (id) => 'id=$id',
    );
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) {
    final assignments = values.keys.map((k) => '$k = ?').join(', ');
    final sql = 'UPDATE${_conflictClause(conflictAlgorithm)} $table SET $assignments'
        '${where == null ? '' : ' WHERE $where'}';
    final args = [...values.values, ...?whereArgs];
    return _timed(
      'update($table)',
      'sql=$sql args=$args',
      () => _database.update(table, values,
          where: where, whereArgs: whereArgs, conflictAlgorithm: conflictAlgorithm),
      describeResult: (count) => 'affected=$count',
    );
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) {
    final sql = 'DELETE FROM $table${where == null ? '' : ' WHERE $where'}';
    return _timed(
      'delete($table)',
      'sql=$sql args=$whereArgs',
      () => _database.delete(table, where: where, whereArgs: whereArgs),
      describeResult: (count) => 'affected=$count',
    );
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) =>
      _timed(
        'rawQuery',
        'sql=$sql args=$arguments',
        () => _database.rawQuery(sql, arguments),
        describeResult: (rows) => 'rows=${rows.length}',
      );

  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) =>
      _timed(
        'transaction',
        'exclusive=$exclusive',
        () => _database.transaction(action, exclusive: exclusive),
        describeResult: (_) => 'done',
      );

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
