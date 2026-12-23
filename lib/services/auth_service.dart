import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/app_user.dart';

abstract class AuthService {
  AppUser? get currentUser;
  bool get hasPersistedSession;
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    String recoveryKeyword = '',
  });
  Future<void> updateProfile(String name, String email);
  Future<void> resetPassword(
    String email,
    String recoveryKeyword,
    String newPassword,
  );
  Future<void> signOut();
}

class DemoAuthService implements AuthService {
  final Map<String, ({AppUser user, String passwordHash, String recoveryHash})>
  _accounts = {
    'ahmed@example.com': (
      user: const AppUser(
        id: 'demo-user',
        displayName: 'Ahmed Mohamed',
        email: 'ahmed@example.com',
        avatarAsset: 'assets/illustrations/avatar.png',
      ),
      passwordHash: DatabaseHelper.hashPassword('demo1234'),
      recoveryHash: DatabaseHelper.hashPassword('cairo'),
    ),
  };

  AppUser? _user = const AppUser(
    id: 'demo-user',
    displayName: 'Ahmed Mohamed',
    email: 'ahmed@example.com',
    avatarAsset: 'assets/illustrations/avatar.png',
  );

  @override
  AppUser? get currentUser => _user;

  @override
  bool get hasPersistedSession => false;

  @override
  Future<AppUser> signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final record = _accounts[cleanEmail];
    if (record == null) {
      throw Exception('No account found for $cleanEmail.');
    }
    if (!DatabaseHelper.verifyPassword(password, record.passwordHash)) {
      throw Exception('Incorrect password. Please try again.');
    }
    _user = record.user;
    return _user!;
  }

  @override
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    String recoveryKeyword = '',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(cleanEmail)) {
      throw Exception('An account with $cleanEmail already exists.');
    }
    final cleanRecovery = recoveryKeyword.trim().toLowerCase();
    final user = AppUser(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      displayName: name.trim(),
      email: cleanEmail,
      avatarAsset: 'assets/illustrations/avatar.png',
    );
    _accounts[cleanEmail] = (
      user: user,
      passwordHash: DatabaseHelper.hashPassword(password),
      recoveryHash: DatabaseHelper.hashPassword(
        cleanRecovery.isEmpty ? 'cairo' : cleanRecovery,
      ),
    );
    _user = user;
    return user;
  }

  @override
  Future<void> updateProfile(String name, String email) async {
    if (_user == null) return;
    final cleanEmail = email.trim().toLowerCase();
    final existing = _accounts[cleanEmail];
    if (existing != null && existing.user.id != _user!.id) {
      throw Exception('Another account already uses $cleanEmail.');
    }
    final oldKey = _user!.email.toLowerCase();
    final oldRecord = _accounts.remove(oldKey);
    final updated = AppUser(
      id: _user!.id,
      displayName: name.trim(),
      email: cleanEmail,
      avatarAsset: _user!.avatarAsset,
    );
    _accounts[cleanEmail] = (
      user: updated,
      passwordHash:
          oldRecord?.passwordHash ?? DatabaseHelper.hashPassword('demo1234'),
      recoveryHash:
          oldRecord?.recoveryHash ?? DatabaseHelper.hashPassword('cairo'),
    );
    _user = updated;
  }

  @override
  Future<void> resetPassword(
    String email,
    String recoveryKeyword,
    String newPassword,
  ) async {
    final cleanEmail = email.trim().toLowerCase();
    final record = _accounts[cleanEmail];
    if (record == null) {
      throw Exception('No account found for $cleanEmail.');
    }
    if (!DatabaseHelper.verifyPassword(
      recoveryKeyword.trim().toLowerCase(),
      record.recoveryHash,
    )) {
      throw Exception('Incorrect recovery keyword.');
    }
    if (newPassword.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }
    _accounts[cleanEmail] = (
      user: record.user,
      passwordHash: DatabaseHelper.hashPassword(newPassword),
      recoveryHash: record.recoveryHash,
    );
  }

  @override
  Future<void> signOut() async {
    _user = null;
  }
}

class LocalAuthService implements AuthService {
  LocalAuthService._(this._db, this._prefs, this._user, this._restored);

  static const _sessionKey = 'logged_in_user_id';

  final Database _db;
  final SharedPreferences _prefs;
  AppUser? _user;
  final bool _restored;

  static Future<LocalAuthService> open(SharedPreferences prefs) async {
    final db = await DatabaseHelper.instance.database;
    AppUser? restored;
    final savedId = prefs.getString(_sessionKey);
    if (savedId != null) {
      final rows = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [savedId],
      );
      if (rows.isNotEmpty) {
        restored = _fromRow(rows.first);
      }
    }
    return LocalAuthService._(db, prefs, restored, restored != null);
  }

  @override
  AppUser? get currentUser => _user;

  @override
  bool get hasPersistedSession => _restored && _user != null;

  @override
  Future<AppUser> signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final rows = await _db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [cleanEmail],
    );
    if (rows.isEmpty) {
      throw Exception('No account found for $cleanEmail.');
    }
    final expectedHash = rows.first['password_hash'] as String;
    if (!DatabaseHelper.verifyPassword(password, expectedHash)) {
      throw Exception('Incorrect password. Please try again.');
    }
    // Upgrade legacy v1 unsalted hashes transparently on successful login.
    if (DatabaseHelper.needsRehash(expectedHash)) {
      await _db.update(
        'users',
        {'password_hash': DatabaseHelper.hashPassword(password)},
        where: 'id = ?',
        whereArgs: [rows.first['id']],
      );
    }
    _user = _fromRow(rows.first);
    await _prefs.setString(_sessionKey, _user!.id);
    return _user!;
  }

  @override
  Future<AppUser> signUp(
    String name,
    String email,
    String password, {
    String recoveryKeyword = '',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanRecovery = recoveryKeyword.trim().toLowerCase();
    if (cleanRecovery.length < 3) {
      throw Exception('Recovery keyword must be at least 3 characters.');
    }
    final existing = await _db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [cleanEmail],
    );
    if (existing.isNotEmpty) {
      throw Exception('An account with $cleanEmail already exists.');
    }
    final id = 'user-${DateTime.now().millisecondsSinceEpoch}';
    final user = AppUser(
      id: id,
      displayName: name.trim(),
      email: cleanEmail,
      avatarAsset: 'assets/illustrations/avatar.png',
    );
    await _db.insert('users', {
      'id': user.id,
      'display_name': user.displayName,
      'email': user.email,
      'password_hash': DatabaseHelper.hashPassword(password),
      'recovery_hash': DatabaseHelper.hashPassword(cleanRecovery),
      'avatar_asset': user.avatarAsset,
    });
    _user = user;
    await _prefs.setString(_sessionKey, user.id);
    return user;
  }

  @override
  Future<void> updateProfile(String name, String email) async {
    if (_user == null) return;
    final cleanEmail = email.trim().toLowerCase();
    final conflict = await _db.query(
      'users',
      where: 'LOWER(email) = ? AND id != ?',
      whereArgs: [cleanEmail, _user!.id],
    );
    if (conflict.isNotEmpty) {
      throw Exception('Another account already uses $cleanEmail.');
    }
    final updated = AppUser(
      id: _user!.id,
      displayName: name.trim(),
      email: cleanEmail,
      avatarAsset: _user!.avatarAsset,
    );
    await _db.update(
      'users',
      {'display_name': updated.displayName, 'email': updated.email},
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    _user = updated;
  }

  @override
  Future<void> resetPassword(
    String email,
    String recoveryKeyword,
    String newPassword,
  ) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanRecovery = recoveryKeyword.trim().toLowerCase();
    if (newPassword.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }
    final rows = await _db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [cleanEmail],
    );
    if (rows.isEmpty) {
      throw Exception('No local account found for $cleanEmail.');
    }
    final storedRecovery = rows.first['recovery_hash'] as String?;
    if (storedRecovery == null ||
        !DatabaseHelper.verifyPassword(cleanRecovery, storedRecovery)) {
      throw Exception('Incorrect recovery keyword. Password was not changed.');
    }
    await _db.update(
      'users',
      {'password_hash': DatabaseHelper.hashPassword(newPassword)},
      where: 'id = ?',
      whereArgs: [rows.first['id']],
    );
  }

  @override
  Future<void> signOut() async {
    _user = null;
    await _prefs.remove(_sessionKey);
  }

  static AppUser _fromRow(Map<String, Object?> row) => AppUser(
    id: row['id'] as String,
    displayName: row['display_name'] as String,
    email: row['email'] as String,
    avatarAsset: row['avatar_asset'] as String?,
  );
}
