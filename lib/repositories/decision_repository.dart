import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/criterion.dart';
import '../models/decision.dart';
import '../models/decision_option.dart';

abstract class DecisionRepository {
  List<Decision> getAll();
  Future<void> save(Decision decision);
  Future<void> delete(String id);
  Future<void> switchUser(
    String? userId, {
    List<Decision> seedForNewUser = const [],
  });
}

class MemoryDecisionRepository implements DecisionRepository {
  MemoryDecisionRepository(List<Decision> seed, {String initialUserId = 'demo-user'})
    : _activeUserId = initialUserId,
      _itemsByUser = {initialUserId: List<Decision>.from(seed)};

  String? _activeUserId;
  final Map<String, List<Decision>> _itemsByUser;

  List<Decision> get _activeList {
    final uid = _activeUserId;
    if (uid == null) return const [];
    return _itemsByUser.putIfAbsent(uid, () => <Decision>[]);
  }

  @override
  List<Decision> getAll() => List<Decision>.unmodifiable(_activeList);

  @override
  Future<void> save(Decision decision) async {
    if (_activeUserId == null) {
      throw StateError('Cannot save decision without an active user.');
    }
    final list = _activeList;
    final index = list.indexWhere((item) => item.id == decision.id);
    if (index == -1) {
      list.insert(0, decision);
    } else {
      list[index] = decision;
    }
  }

  @override
  Future<void> delete(String id) async {
    if (_activeUserId == null) return;
    _activeList.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> switchUser(
    String? userId, {
    List<Decision> seedForNewUser = const [],
  }) async {
    _activeUserId = userId;
    if (userId != null && !_itemsByUser.containsKey(userId)) {
      _itemsByUser[userId] = List<Decision>.from(seedForNewUser);
    }
  }
}

class SqliteDecisionRepository implements DecisionRepository {
  SqliteDecisionRepository._(this._db, this._activeUserId, List<Decision> initial)
    : _cache = List<Decision>.from(initial);

  final Database _db;
  String? _activeUserId;
  final List<Decision> _cache;

  static Future<SqliteDecisionRepository> open(
    List<Decision> demoSeed, {
    required String? initialUserId,
  }) async {
    final db = await DatabaseHelper.instance.database;

    // Seed sample decisions for the default demo account once if it has none.
    final demoCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM decisions WHERE user_id = ?',
        ['demo-user'],
      ),
    );
    final repo = SqliteDecisionRepository._(db, initialUserId, const []);
    if ((demoCount ?? 0) == 0 && demoSeed.isNotEmpty) {
      for (final decision in demoSeed) {
        await repo._persistSave(decision, 'demo-user');
      }
    }
    if (initialUserId != null) {
      final loaded = await _loadAll(db, initialUserId);
      repo._cache.addAll(loaded);
    }
    return repo;
  }

  @override
  List<Decision> getAll() => List<Decision>.unmodifiable(_cache);

  @override
  Future<void> save(Decision decision) async {
    final uid = _activeUserId;
    if (uid == null) {
      throw StateError('Cannot save decision without an active user.');
    }
    await _persistSave(decision, uid);
    final index = _cache.indexWhere((item) => item.id == decision.id);
    if (index == -1) {
      _cache.insert(0, decision);
    } else {
      _cache[index] = decision;
    }
  }

  @override
  Future<void> delete(String id) async {
    final uid = _activeUserId;
    if (uid == null) return;
    await _db.delete(
      'decisions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
    );
    _cache.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> switchUser(
    String? userId, {
    List<Decision> seedForNewUser = const [],
  }) async {
    _activeUserId = userId;
    _cache.clear();
    if (userId == null) return;
    var loaded = await _loadAll(_db, userId);
    if (loaded.isEmpty && seedForNewUser.isNotEmpty) {
      for (final decision in seedForNewUser) {
        await _persistSave(decision, userId);
      }
      loaded = await _loadAll(_db, userId);
    }
    _cache.addAll(loaded);
  }

  Future<void> _persistSave(Decision decision, String userId) async {
    await _db.transaction((txn) async {
      await txn.insert(
        'decisions',
        {
          'id': decision.id,
          'user_id': userId,
          'title': decision.title,
          'description': decision.description,
          'category': decision.category,
          'status': decision.status.name,
          'created_at': decision.createdAt.toIso8601String(),
          'updated_at': decision.updatedAt.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await txn.delete(
        'options',
        where: 'decision_id = ?',
        whereArgs: [decision.id],
      );
      for (var i = 0; i < decision.options.length; i++) {
        final opt = decision.options[i];
        await txn.insert('options', {
          'id': opt.id,
          'decision_id': decision.id,
          'name': opt.name,
          'subtitle': opt.subtitle,
          'sort_order': i,
        });
      }

      await txn.delete(
        'criteria',
        where: 'decision_id = ?',
        whereArgs: [decision.id],
      );
      for (var i = 0; i < decision.criteria.length; i++) {
        final c = decision.criteria[i];
        await txn.insert('criteria', {
          'id': c.id,
          'decision_id': decision.id,
          'name': c.name,
          'weight': c.weight,
          'is_cost': c.isCost ? 1 : 0,
          'sort_order': i,
        });
      }

      await txn.delete(
        'ratings',
        where: 'decision_id = ?',
        whereArgs: [decision.id],
      );
      for (final critEntry in decision.ratings.entries) {
        for (final optEntry in critEntry.value.entries) {
          await txn.insert('ratings', {
            'decision_id': decision.id,
            'criterion_id': critEntry.key,
            'option_id': optEntry.key,
            'score': optEntry.value,
          });
        }
      }
    });
  }

  static Future<List<Decision>> _loadAll(Database db, String userId) async {
    final rows = await db.query(
      'decisions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    final result = <Decision>[];

    for (final row in rows) {
      final id = row['id'] as String;

      final optRows = await db.query(
        'options',
        where: 'decision_id = ?',
        whereArgs: [id],
        orderBy: 'sort_order ASC',
      );
      final options = optRows
          .map(
            (r) => DecisionOption(
              id: r['id'] as String,
              name: r['name'] as String,
              subtitle: r['subtitle'] as String,
            ),
          )
          .toList();

      final critRows = await db.query(
        'criteria',
        where: 'decision_id = ?',
        whereArgs: [id],
        orderBy: 'sort_order ASC',
      );
      final criteria = critRows
          .map(
            (r) => Criterion(
              id: r['id'] as String,
              name: r['name'] as String,
              weight: (r['weight'] as num).toDouble(),
              isCost: (r['is_cost'] as int) == 1,
            ),
          )
          .toList();

      final rateRows = await db.query(
        'ratings',
        where: 'decision_id = ?',
        whereArgs: [id],
      );
      final ratings = <String, Map<String, double>>{};
      for (final r in rateRows) {
        final cId = r['criterion_id'] as String;
        final oId = r['option_id'] as String;
        final score = (r['score'] as num).toDouble();
        ratings.putIfAbsent(cId, () => {})[oId] = score;
      }

      result.add(
        Decision(
          id: id,
          title: row['title'] as String,
          description: row['description'] as String,
          category: row['category'] as String,
          options: options,
          criteria: criteria,
          ratings: ratings,
          status: DecisionStatus.values.byName(row['status'] as String),
          createdAt: DateTime.parse(row['created_at'] as String),
          updatedAt: DateTime.parse(row['updated_at'] as String),
        ),
      );
    }
    return result;
  }
}
