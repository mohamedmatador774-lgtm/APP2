import 'package:hive_flutter/hive_flutter.dart';

/// Manages opening and accessing all local Hive boxes for LifeStream.
class HiveService {
  static const String usersBoxName = 'users';
  static const String hospitalsBoxName = 'hospitals';
  static const String bloodRequestsBoxName = 'blood_requests';
  static const String donationsBoxName = 'donations';
  static const String notificationsBoxName = 'notifications';
  static const String settingsBoxName = 'settings';

  late final Box<String> usersBox;
  late final Box<String> hospitalsBox;
  late final Box<String> bloodRequestsBox;
  late final Box<String> donationsBox;
  late final Box<String> notificationsBox;
  late final Box<String> settingsBox;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Initializes Hive (via [testDirectory] in tests or `initFlutter` in app)
  /// and opens every collection box.
  Future<void> init({String? testDirectory}) async {
    if (_initialized) return;
    if (testDirectory != null) {
      Hive.init(testDirectory);
    } else {
      await Hive.initFlutter();
    }

    usersBox = await Hive.openBox<String>(usersBoxName);
    hospitalsBox = await Hive.openBox<String>(hospitalsBoxName);
    bloodRequestsBox = await Hive.openBox<String>(bloodRequestsBoxName);
    donationsBox = await Hive.openBox<String>(donationsBoxName);
    notificationsBox = await Hive.openBox<String>(notificationsBoxName);
    settingsBox = await Hive.openBox<String>(settingsBoxName);
    _initialized = true;
  }

  /// Closes all opened boxes (primarily used in unit tests).
  Future<void> close() async {
    if (!_initialized) return;
    await Hive.close();
    _initialized = false;
  }
}
