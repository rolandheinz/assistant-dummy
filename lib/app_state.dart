// App-wide UI state: appearance, sidebar collapse, acronyms, meeting tags,
// live capture.
// Appearance, sidebar, acronyms and meeting tags are persisted (shared_preferences).

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/acronym.dart';
import 'data/sample_data.dart';

export 'data/sample_data.dart' show CaptureType;

enum Destination { chat, meetings, search, acronyms, customization, insights, settings }

class CaptureSession {
  CaptureSession(this.title, this.type, {required this.link, this.password});
  final String title;
  final CaptureType type;
  final String link;

  /// Only for [CaptureType.secret].
  final String? password;
}


class AppState extends ChangeNotifier {
  AppState(this._prefs)
      : _themeMode = ThemeMode.values.byName(_prefs.getString(_kTheme) ?? ThemeMode.system.name),
        _collapsed = _prefs.getBool(_kCollapsed) ?? false,
        _acronyms = _loadAcronyms(_prefs),
        _tags = _loadTags(_prefs);

  static const _kTheme = 'da.themeMode';
  static const _kCollapsed = 'da.sidebarCollapsed';
  static const _kAcronyms = 'da.acronyms';
  static const _kTags = 'da.meetingTags';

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

  // Acronyms the user provided (Settings → Acronyms). Persisted locally;
  // replace with your API.
  final List<Acronym> _acronyms;
  List<Acronym> get acronyms => List.unmodifiable(_acronyms);

  static List<Acronym> _loadAcronyms(SharedPreferences prefs) {
    final raw = prefs.getString(_kAcronyms);
    if (raw == null) return [...sampleAcronyms]; // first start: show examples
    try {
      return [for (final e in jsonDecode(raw) as List) Acronym.fromJson(e as Map<String, dynamic>)];
    } catch (_) {
      return [];
    }
  }

  void _saveAcronyms() {
    _prefs.setString(_kAcronyms, jsonEncode([for (final a in _acronyms) a.toJson()]));
    notifyListeners();
  }

  /// Adds or updates (same id) an entry.
  void saveAcronym(Acronym a) {
    final i = _acronyms.indexWhere((e) => e.id == a.id);
    i < 0 ? _acronyms.add(a) : _acronyms[i] = a;
    _saveAcronyms();
  }

  void saveAcronyms(Iterable<Acronym> list) {
    for (final a in list) {
      final i = _acronyms.indexWhere((e) => e.id == a.id);
      i < 0 ? _acronyms.add(a) : _acronyms[i] = a;
    }
    _saveAcronyms();
  }

  /// Adds the example entries that aren't there yet.
  void loadExampleAcronyms() => saveAcronyms(sampleAcronyms.where((s) => !_acronyms.any((a) => a.id == s.id)));

  void removeAcronym(String id) {
    _acronyms.removeWhere((e) => e.id == id);
    _saveAcronyms();
  }

  // Meeting tags the user set, by meeting id. Persisted locally; meetings
  // without an entry show their sample tags. Replace with your API.
  final Map<String, List<String>> _tags;

  static Map<String, List<String>> _loadTags(SharedPreferences prefs) {
    final raw = prefs.getString(_kTags);
    if (raw == null) return {};
    try {
      return {for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries) e.key: [...(e.value as List).cast<String>()]};
    } catch (_) {
      return {};
    }
  }

  List<String> tagsFor(Meeting m) => List.unmodifiable(_tags[m.id] ?? m.tags);

  /// Every tag in use, for suggestions. Sorted, case-insensitive unique.
  List<String> get allTags {
    final seen = <String, String>{};
    for (final m in [...pastMeetings, ...upcomingMeetings]) {
      for (final t in tagsFor(m)) {
        seen.putIfAbsent(t.toLowerCase(), () => t);
      }
    }
    return seen.values.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  /// Adds [tag] unless the meeting already has it (case-insensitive). Returns
  /// false if nothing was added.
  bool addTag(Meeting m, String tag) {
    final t = tag.trim();
    final tags = [...tagsFor(m)];
    if (t.isEmpty || tags.any((e) => e.toLowerCase() == t.toLowerCase())) return false;
    _setTags(m, tags..add(t));
    return true;
  }

  void removeTag(Meeting m, String tag) => _setTags(m, [...tagsFor(m)]..remove(tag));

  void _setTags(Meeting m, List<String> tags) {
    _tags[m.id] = tags;
    _prefs.setString(_kTags, jsonEncode(_tags));
    notifyListeners();
  }

  // Current screen
  Destination _destination = Destination.chat;
  Destination get destination => _destination;
  void goTo(Destination d) {
    _destination = d;
    notifyListeners();
  }

  /// The meeting the Meetings page shows. Set by search results (and by
  /// selecting a meeting on Meetings, so it's still selected when you return).
  /// Setting it doesn't rebuild: Meetings tracks its own selection.
  String? meetingId;

  /// Opens a meeting's details on the Meetings page.
  void openMeeting(String id) {
    meetingId = id;
    goTo(Destination.meetings);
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
