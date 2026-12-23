import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/samples.dart';
import '../models/app_user.dart';
import '../models/decision.dart';
import '../repositories/decision_repository.dart';
import '../services/auth_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    AuthService? authService,
    DecisionRepository? repository,
    SharedPreferences? prefs,
  }) : authService = authService ?? DemoAuthService(),
       repository = repository ?? MemoryDecisionRepository(samples()),
       _prefs = prefs;

  static const List<String> _defaultCategories = [
    'Technology',
    'Education',
    'Travel',
    'Career',
    'Home',
    'Personal',
    'Other',
  ];

  static Future<AppState> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    // sqflite runs on Android, iOS, and macOS; web falls back cleanly without crashing.
    AuthService auth;
    DecisionRepository repo;
    if (kIsWeb) {
      auth = DemoAuthService();
      repo = MemoryDecisionRepository(samples());
    } else {
      auth = await LocalAuthService.open(prefs);
      repo = await SqliteDecisionRepository.open(
        samples(),
        initialUserId: auth.currentUser?.id,
      );
    }

    final state = AppState(
      authService: auth,
      repository: repo,
      prefs: prefs,
    );

    state.dark = prefs.getBool('pref_dark') ?? false;
    state.alerts = prefs.getBool('pref_alerts') ?? true;
    state._loadUserPreferences(auth.currentUser?.id);

    return state;
  }

  final AuthService authService;
  final DecisionRepository repository;
  final SharedPreferences? _prefs;

  bool isLoading = false;
  String? errorMessage;

  bool get hasPersistedSession => authService.hasPersistedSession;

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  AppUser get user =>
      profile ??
      authService.currentUser ??
      const AppUser(
        id: 'demo-user',
        displayName: 'Ahmed Mohamed',
        email: 'ahmed@example.com',
        avatarAsset: 'assets/illustrations/avatar.png',
      );

  List<Decision> get decisions => repository.getAll();

  Decision? decisionById(String id) {
    for (final decision in decisions) {
      if (decision.id == id) return decision;
    }
    return null;
  }

  Future<bool> saveDecision(Decision decision) async {
    errorMessage = null;
    try {
      await repository.save(decision.copyWith(updatedAt: DateTime.now()));
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Could not save decision: ${e.toString().replaceFirst('Exception: ', '')}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDecision(String id) async {
    errorMessage = null;
    try {
      await repository.delete(id);
      favorites.remove(id);
      unread.remove(id);
      _saveUserLists();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Could not delete decision: ${e.toString().replaceFirst('Exception: ', '')}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> markCompleted(String id) async {
    final decision = decisionById(id);
    if (decision == null) return false;
    return saveDecision(decision.copyWith(status: DecisionStatus.completed));
  }

  Future<void> signIn(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final loggedIn = await authService.signIn(email, password);
      profile = null;
      await repository.switchUser(loggedIn.id);
      _loadUserPreferences(loggedIn.id);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(
    String name,
    String email,
    String password, {
    String recoveryKeyword = '',
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final created = await authService.signUp(
        name,
        email,
        password,
        recoveryKeyword: recoveryKeyword,
      );
      profile = null;
      // New accounts start with a clean isolated workspace (can use Templates anytime).
      await repository.switchUser(created.id);
      _loadUserPreferences(created.id);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(
    String email,
    String recoveryKeyword,
    String newPassword,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await authService.resetPassword(email, recoveryKeyword, newPassword);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    profile = null;
    await authService.signOut();
    await repository.switchUser(null);
    favorites.clear();
    unread.clear();
    notifyListeners();
  }

  int example = 0;
  double priority = 60;
  final categories = List<String>.from(_defaultCategories);

  void addCategory(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return;
    categories.add(clean);
    _prefs?.setStringList(_prefKey('categories'), categories);
    notifyListeners();
  }

  bool dark = false;
  bool alerts = true;
  final favorites = <String>{'laptop', 'travel'};
  final unread = <String>{'job', 'phone'};
  AppUser? profile;

  Future<bool> editUser(String name, String email) async {
    errorMessage = null;
    try {
      await authService.updateProfile(name, email);
      profile = authService.currentUser ??
          AppUser(
            id: user.id,
            displayName: name.trim(),
            email: email.trim().toLowerCase(),
            avatarAsset: user.avatarAsset,
          );
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void toggleStar(String id) {
    if (!favorites.add(id)) favorites.remove(id);
    _saveUserLists();
    notifyListeners();
  }

  void setDark(bool value) {
    dark = value;
    _prefs?.setBool('pref_dark', value);
    notifyListeners();
  }

  void setAlerts(bool value) {
    alerts = value;
    _prefs?.setBool('pref_alerts', value);
    notifyListeners();
  }

  void markRead([String? id]) {
    if (id == null) {
      unread.clear();
    } else {
      unread.remove(id);
    }
    _saveUserLists();
    notifyListeners();
  }

  String _prefKey(String base, [String? uid]) =>
      'pref_${base}_${uid ?? authService.currentUser?.id ?? 'demo-user'}';

  void _loadUserPreferences(String? uid) {
    categories
      ..clear()
      ..addAll(_defaultCategories);
    favorites.clear();
    unread.clear();

    if (uid == null) return;

    final savedCats = _prefs?.getStringList(_prefKey('categories', uid));
    if (savedCats != null && savedCats.isNotEmpty) {
      categories
        ..clear()
        ..addAll(savedCats);
    }

    final savedFavs = _prefs?.getStringList(_prefKey('favorites', uid));
    if (savedFavs != null) {
      favorites.addAll(savedFavs);
    } else if (uid == 'demo-user') {
      favorites.addAll(const {'laptop', 'travel'});
    }

    final savedUnread = _prefs?.getStringList(_prefKey('unread', uid));
    if (savedUnread != null) {
      unread.addAll(savedUnread);
    } else if (uid == 'demo-user') {
      unread.addAll(const {'job', 'phone'});
    }
  }

  void _saveUserLists() {
    if (authService.currentUser == null) return;
    _prefs?.setStringList(_prefKey('favorites'), favorites.toList());
    _prefs?.setStringList(_prefKey('unread'), unread.toList());
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
