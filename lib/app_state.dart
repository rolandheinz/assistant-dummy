// App-wide UI state: appearance, sidebar collapse, live capture.
// Appearance and sidebar state are persisted (shared_preferences).

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Destination { chat, meetings, customization, insights, settings }

class CaptureSession {
  CaptureSession(this.title, this.type);
  final String title;
  final CaptureType type;
}

enum CaptureType { online, inPerson, upload }

class AppState extends ChangeNotifier {
  AppState(this._prefs)
      : _themeMode = ThemeMode.values.byName(_prefs.getString(_kTheme) ?? ThemeMode.system.name),
        _collapsed = _prefs.getBool(_kCollapsed) ?? false;

  static const _kTheme = 'da.themeMode';
  static const _kCollapsed = 'da.sidebarCollapsed';

  final SharedPreferences _prefs;

  static Future<AppState> load() async => AppState(await SharedPreferences.getInstance());

  // Appearance: System (default) / Light / Dark
  ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode m) {
    _themeMode = m;
    _prefs.setString(_kTheme, m.name);
    notifyListeners();
  }

  // Sidebar collapsed (desktop)
  bool _collapsed;
  bool get sidebarCollapsed => _collapsed;
  void toggleSidebar() {
    _collapsed = !_collapsed;
    _prefs.setBool(_kCollapsed, _collapsed);
    notifyListeners();
  }

  // Current screen
  Destination _destination = Destination.chat;
  Destination get destination => _destination;
  void goTo(Destination d) {
    _destination = d;
    notifyListeners();
  }

  // Signed in (fake for the prototype)
  bool _signedIn = false;
  bool get signedIn => _signedIn;
  void signIn() {
    _signedIn = true;
    _destination = Destination.chat;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    notifyListeners();
  }

  // Live capture shown at the top of the calendar panel
  CaptureSession? _live;
  CaptureSession? get liveCapture => _live;
  void startCapture(CaptureSession s) {
    _live = s;
    notifyListeners();
  }

  void stopCapture() {
    _live = null;
    notifyListeners();
  }
}

/// Gives widgets access to [AppState] and rebuilds them when it changes.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}
