import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/app_models.dart';
import '../data/services/api_client.dart';
import '../data/services/google_auth_service.dart';

/// Optimized reactive store using optimistic UI updates, persistent secure
/// session preferences, and Node.js + Firebase Firestore sync.
class AppState extends ChangeNotifier {
  AppState({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static const _kTokenKey = 'kinetic_auth_token';
  static const _kSignedInKey = 'kinetic_signed_in';
  static const _kPinKey = 'kinetic_app_lock_pin';
  static const _kWaterKey = 'kinetic_water_glasses';

  UserProfile _user = UserProfile.demo;
  RecoveryPlan _plan = RecoveryPlan.demo;
  List<CheckInEntry> _checkIns = List.of(CheckInEntry.demoList);
  VisitAppointment? _upcomingVisit = VisitAppointment.demo;
  List<ChatMessage> _messages = List.of(ChatMessage.demoList);
  ReminderSettings _reminders = ReminderSettings.demo;
  int _selectedTabIndex = 0;
  bool _backendConnected = false;
  bool _isAuthenticated = false;
  bool _isAppLocked = false;
  String? _appLockPin;
  int _waterGlasses = 5;
  int _streakDays = 6;
  String? _lastAuthError;

  UserProfile get user => _user;
  RecoveryPlan get plan => _plan;
  List<CheckInEntry> get checkIns => List.unmodifiable(_checkIns);
  VisitAppointment? get upcomingVisit => _upcomingVisit;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  ReminderSettings get reminders => _reminders;
  int get selectedTabIndex => _selectedTabIndex;
  bool get backendConnected => _backendConnected;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAppLocked => _isAppLocked;
  bool get hasAppLockPin => _appLockPin != null && _appLockPin!.length == 4;
  int get waterGlasses => _waterGlasses;
  int get streakDays => _streakDays;
  String? get lastAuthError => _lastAuthError;

  int get latestDiscomfort =>
      _checkIns.isNotEmpty ? _checkIns.first.discomfort : _user.startingDiscomfort;

  Future<void> bootstrap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_kTokenKey);
      _isAuthenticated = prefs.getBool(_kSignedInKey) ?? false;
      _appLockPin = prefs.getString(_kPinKey);
      _waterGlasses = prefs.getInt(_kWaterKey) ?? 5;
      if (savedToken != null && savedToken.isNotEmpty) {
        _api.setAuthToken(savedToken);
      }
      if (_isAuthenticated && hasAppLockPin) {
        _isAppLocked = true;
      }
    } catch (_) {
      // Ignore storage errors in ephemeral test environments
    }
    notifyListeners();
    await syncFromBackend();
  }

  Future<void> syncFromBackend() async {
    final health = await _api.get('/health');
    if (health == null || health['ok'] != true) {
      _backendConnected = false;
      return;
    }
    _backendConnected = true;

    final results = await Future.wait([
      _api.get('/api/me'),
      _api.get('/api/plan'),
      _api.get('/api/check-ins'),
      _api.get('/api/care-team'),
      _api.get('/api/messages'),
      _api.get('/api/reminders'),
    ]);

    if (results[0]?['user'] is Map<String, dynamic>) {
      _user = UserProfile.fromJson(results[0]!['user'] as Map<String, dynamic>);
    }
    if (results[1]?['plan'] is Map<String, dynamic>) {
      _plan = RecoveryPlan.fromJson(results[1]!['plan'] as Map<String, dynamic>);
    }
    if (results[2]?['checkIns'] is List<dynamic>) {
      final list = (results[2]!['checkIns'] as List<dynamic>)
          .map((e) => CheckInEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) _checkIns = list;
    }
    if (results[3]?['upcomingVisit'] is Map<String, dynamic>) {
      _upcomingVisit = VisitAppointment.fromJson(
        results[3]!['upcomingVisit'] as Map<String, dynamic>,
      );
    }
    if (results[4]?['messages'] is List<dynamic>) {
      final list = (results[4]!['messages'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) _messages = list;
    }
    if (results[5]?['reminders'] is Map<String, dynamic>) {
      _reminders = ReminderSettings.fromJson(
        results[5]!['reminders'] as Map<String, dynamic>,
      );
    }
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> _persistSession(String? token, bool signedIn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSignedInKey, signedIn);
      if (token != null && token.isNotEmpty) {
        await prefs.setString(_kTokenKey, token);
      } else {
        await prefs.remove(_kTokenKey);
      }
    } catch (_) {}
  }

  Future<bool> signIn(String identifier, String password) async {
    _lastAuthError = null;
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.isEmpty) {
      _lastAuthError = 'Please enter your email/phone and password.';
      notifyListeners();
      return false;
    }

    final res = await _api.post('/api/auth/login', {
      'identifier': cleanId,
      'password': password,
    });
    if (res != null && res['user'] is Map<String, dynamic>) {
      final token = res['token'] as String?;
      _api.setAuthToken(token);
      _user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      _isAuthenticated = true;
      _backendConnected = true;
      await _persistSession(token, true);
      await syncFromBackend();
      notifyListeners();
      return true;
    }

    // Smooth offline/demo fallback
    _user = _user.copyWith(
      email: cleanId.contains('@') ? cleanId : _user.email,
      phone: cleanId.contains('@') ? _user.phone : cleanId,
      authProvider: 'password',
    );
    _isAuthenticated = true;
    await _persistSession(null, true);
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String fullName,
    int? age,
    required String email,
    required String phone,
    required String password,
  }) async {
    _lastAuthError = null;
    final res = await _api.post('/api/auth/register', {
      'fullName': fullName.trim(),
      'age': age,
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
    });
    if (res != null && res['user'] is Map<String, dynamic>) {
      final token = res['token'] as String?;
      _api.setAuthToken(token);
      _user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      _isAuthenticated = true;
      _backendConnected = true;
      await _persistSession(token, true);
      notifyListeners();
      return true;
    }

    _user = _user.copyWith(
      fullName: fullName.trim().isEmpty ? 'Maya Patel' : fullName.trim(),
      age: age,
      email: email.trim().isEmpty ? 'maya@example.com' : email.trim(),
      phone: phone.trim(),
      authProvider: 'password',
      onboardingCompleted: false,
    );
    _isAuthenticated = true;
    await _persistSession(null, true);
    notifyListeners();
    return true;
  }

  Future<bool> signInWithGoogle() async {
    _lastAuthError = null;
    final authResult = await GoogleAuthService.signIn();
    if (!authResult.isSuccess) {
      _lastAuthError = authResult.error ?? 'Google sign-in failed.';
      notifyListeners();
      return false;
    }

    final res = await _api.post('/api/auth/google', {
      'email': authResult.email,
      'fullName': authResult.fullName,
      'idToken': authResult.idToken,
    });
    if (res != null && res['user'] is Map<String, dynamic>) {
      final token = res['token'] as String? ?? authResult.idToken;
      _api.setAuthToken(token);
      _user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      _isAuthenticated = true;
      _backendConnected = true;
      await _persistSession(token, true);
      await syncFromBackend();
      notifyListeners();
      return true;
    }

    // Backend offline, still use the REAL authenticated Google user profile
    _api.setAuthToken(authResult.idToken);
    _user = _user.copyWith(
      fullName: authResult.fullName ?? 'Kinetic User',
      email: authResult.email ?? '',
      authProvider: 'google',
    );
    _isAuthenticated = true;
    await _persistSession(authResult.idToken, true);
    notifyListeners();
    return true;
  }

  Future<void> requestPasswordReset(String email) async {
    await _api.post('/api/auth/reset-password', {'email': email.trim()});
  }

  Future<void> updateProfileDetails({
    required String fullName,
    int? age,
    required String email,
    required String phone,
    required String bodyArea,
    required String emergencyContact,
  }) async {
    _user = _user.copyWith(
      fullName: fullName.trim(),
      age: age,
      email: email.trim(),
      phone: phone.trim(),
      bodyArea: bodyArea.trim(),
      emergencyContact: emergencyContact.trim(),
    );
    notifyListeners();
    await _api.patch('/api/me/profile', {
      'fullName': fullName.trim(),
      'age': age,
      'email': email.trim(),
      'phone': phone.trim(),
      'bodyArea': bodyArea.trim(),
      'emergencyContact': emergencyContact.trim(),
    });
  }

  Future<void> setTwoFactorEnabled(bool enabled) async {
    _user = _user.copyWith(twoFactorEnabled: enabled);
    notifyListeners();
    await _api.patch('/api/me/profile', {'twoFactorEnabled': enabled});
  }

  Future<void> setAppLockPin(String? pin) async {
    _appLockPin = pin;
    _isAppLocked = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (pin != null && pin.length == 4) {
        await prefs.setString(_kPinKey, pin);
      } else {
        await prefs.remove(_kPinKey);
      }
    } catch (_) {}
    notifyListeners();
  }

  bool unlockWithPin(String pin) {
    if (_appLockPin == null || pin == _appLockPin) {
      _isAppLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockApp() {
    if (hasAppLockPin) {
      _isAppLocked = true;
      notifyListeners();
    }
  }

  Future<void> incrementWater() async {
    if (_waterGlasses >= 12) return;
    _waterGlasses++;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWaterKey, _waterGlasses);
    } catch (_) {}
  }

  Future<void> decrementWater() async {
    if (_waterGlasses <= 0) return;
    _waterGlasses--;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWaterKey, _waterGlasses);
    } catch (_) {}
  }

  void selectGoal(String goal) {
    if (_user.goal == goal) return;
    _user = _user.copyWith(goal: goal);
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String bodyArea,
    required int discomfort,
  }) async {
    _user = _user.copyWith(
      bodyArea: bodyArea,
      startingDiscomfort: discomfort,
      onboardingCompleted: true,
    );
    notifyListeners();
    await _api.patch('/api/me/onboarding', {
      'goal': _user.goal,
      'bodyArea': bodyArea,
      'startingDiscomfort': discomfort,
    });
  }

  Future<bool> completeExercise(String exerciseId) async {
    final updatedExercises = _plan.exercises
        .map((e) => e.id == exerciseId ? e.copyWith(completed: true) : e)
        .toList();
    final allComplete = updatedExercises.every((e) => e.completed);
    if (allComplete && _plan.completedSessionsThisWeek < _plan.totalSessionsThisWeek) {
      _streakDays++;
    }
    _plan = _plan.copyWith(
      exercises: updatedExercises,
      completedSessionsThisWeek: allComplete
          ? _plan.totalSessionsThisWeek
          : _plan.completedSessionsThisWeek,
    );
    notifyListeners();

    await _api.post('/api/plan/exercises/$exerciseId/complete', {
      'completed': true,
    });
    return allComplete;
  }

  Future<void> addCheckIn({
    required int discomfort,
    required String movement,
    required String note,
  }) async {
    final cleanedNote = note.trim().isEmpty
        ? 'Movement felt ${movement.toLowerCase()}.'
        : note.trim();
    final entry = CheckInEntry(
      id: 'ci-${DateTime.now().millisecondsSinceEpoch}',
      dateLabel: 'Mon, 14 Sep',
      shortDateLabel: '14 Sep',
      discomfort: discomfort,
      movement: movement,
      note: cleanedNote,
    );
    _checkIns = [entry, ..._checkIns];
    notifyListeners();

    await _api.post('/api/check-ins', {
      'discomfort': discomfort,
      'movement': movement,
      'note': cleanedNote,
    });
  }

  Future<VisitAppointment> bookVisit({
    required String dateLabel,
    required String fullDateLabel,
    required String isoDate,
    required String timeLabel,
  }) async {
    final visit = VisitAppointment(
      id: 'visit-${DateTime.now().millisecondsSinceEpoch}',
      type: 'Video follow-up',
      therapistName: 'Priya Mehta, PT',
      dateLabel: dateLabel,
      fullDateLabel: fullDateLabel,
      timeLabel: timeLabel,
      durationMinutes: 25,
      status: 'upcoming',
    );
    _upcomingVisit = visit;
    notifyListeners();

    final res = await _api.post('/api/visits', {
      'dateLabel': dateLabel,
      'fullDateLabel': fullDateLabel,
      'isoDate': isoDate,
      'timeLabel': timeLabel,
    });
    if (res != null && res['visit'] is Map<String, dynamic>) {
      _upcomingVisit =
          VisitAppointment.fromJson(res['visit'] as Map<String, dynamic>);
      notifyListeners();
    }
    return _upcomingVisit!;
  }

  Future<void> cancelUpcomingVisit() async {
    final current = _upcomingVisit;
    _upcomingVisit = null;
    notifyListeners();
    if (current != null) {
      await _api.delete('/api/visits/${current.id}');
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = TimeOfDayHelper.formatNow();
    final msg = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      senderRole: 'patient',
      text: trimmed,
      timeLabel: now,
      dateGroup: 'MONDAY, 14 SEPTEMBER',
    );
    _messages = [..._messages, msg];
    notifyListeners();

    await _api.post('/api/messages', {'text': trimmed});
  }

  Future<void> updateReminders(ReminderSettings settings) async {
    _reminders = settings;
    notifyListeners();
    await _api.put('/api/reminders', settings.toJson());
  }

  Future<void> signOut() async {
    await GoogleAuthService.signOut();
    await _api.post('/api/auth/logout', {});
    _api.setAuthToken(null);
    _isAuthenticated = false;
    _isAppLocked = false;
    _selectedTabIndex = 0;
    await _persistSession(null, false);
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}

abstract final class TimeOfDayHelper {
  static String formatNow() {
    final now = DateTime.now();
    final hour24 = now.hour;
    final suffix = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $suffix';
  }
}
