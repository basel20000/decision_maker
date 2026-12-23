import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'decision_maker.db';
  static const _dbVersion = 2;
  static const _hashIterations = 10000;
  static const _hashPrefix = 'v2';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        display_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        recovery_hash TEXT,
        avatar_asset TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE decisions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_decisions_user_id ON decisions(user_id)',
    );

    await db.execute('''
      CREATE TABLE options (
        id TEXT NOT NULL,
        decision_id TEXT NOT NULL,
        name TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        PRIMARY KEY (decision_id, id),
        FOREIGN KEY (decision_id) REFERENCES decisions(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE criteria (
        id TEXT NOT NULL,
        decision_id TEXT NOT NULL,
        name TEXT NOT NULL,
        weight REAL NOT NULL,
        is_cost INTEGER NOT NULL,
        sort_order INTEGER NOT NULL,
        PRIMARY KEY (decision_id, id),
        FOREIGN KEY (decision_id) REFERENCES decisions(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ratings (
        decision_id TEXT NOT NULL,
        criterion_id TEXT NOT NULL,
        option_id TEXT NOT NULL,
        score REAL NOT NULL,
        PRIMARY KEY (decision_id, criterion_id, option_id),
        FOREIGN KEY (decision_id) REFERENCES decisions(id) ON DELETE CASCADE
      )
    ''');

    // Seed default local account matching the prefilled login screen (demo1234).
    // Default local recovery keyword for this seeded account is "cairo".
    await db.insert('users', {
      'id': 'demo-user',
      'display_name': 'Ahmed Mohamed',
      'email': 'ahmed@example.com',
      'password_hash': hashPassword('demo1234'),
      'recovery_hash': hashPassword('cairo'),
      'avatar_asset': 'assets/illustrations/avatar.png',
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN recovery_hash TEXT');
      await db.execute(
        "ALTER TABLE decisions ADD COLUMN user_id TEXT NOT NULL DEFAULT 'demo-user'",
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_decisions_user_id ON decisions(user_id)',
      );
      await db.update(
        'users',
        {'recovery_hash': hashPassword('cairo')},
        where: 'id = ? AND recovery_hash IS NULL',
        whereArgs: ['demo-user'],
      );
    }
  }

  /// Generates a salted, key-stretched HMAC-SHA256 hash formatted as:
  /// `v2$<base64Salt>$<hexDigest>`.
  static String hashPassword(String raw, {List<int>? saltBytes}) {
    final random = Random.secure();
    final salt =
        saltBytes ?? List<int>.generate(16, (_) => random.nextInt(256));
    final derived = _deriveKey(raw, salt);
    return '$_hashPrefix\$${base64UrlEncode(salt)}\$$derived';
  }

  /// Verifies a plaintext password or recovery keyword against a stored hash.
  /// Supports both v2 salted hashes and legacy v1 unsalted SHA-256 hashes.
  static bool verifyPassword(String raw, String storedHash) {
    final parts = storedHash.split('\$');
    if (parts.length == 3 && parts[0] == _hashPrefix) {
      try {
        final salt = base64Url.decode(parts[1]);
        final candidate = _deriveKey(raw, salt);
        return _constantTimeEquals(candidate, parts[2]);
      } catch (_) {
        return false;
      }
    }
    // Backward compatibility for legacy v1 unsalted SHA-256 hashes.
    final legacy = sha256.convert(utf8.encode(raw)).toString();
    return _constantTimeEquals(legacy, storedHash);
  }

  /// Returns true if a stored hash uses the legacy v1 unsalted format.
  static bool needsRehash(String storedHash) {
    return !storedHash.startsWith('$_hashPrefix\$');
  }

  static String _deriveKey(String raw, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(raw));
    var digest = hmac.convert(salt).bytes;
    for (var i = 1; i < _hashIterations; i++) {
      digest = hmac.convert(digest).bytes;
    }
    return Digest(digest).toString();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
