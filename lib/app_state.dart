// App-wide UI state: appearance, sidebar collapse, acronyms, meeting tags,
// K's orb and voice, unlocked orbs, live capture.
// Everything except the current screen and live capture is persisted
// (shared_preferences).

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/acronym.dart';
import 'data/live_meeting.dart';
import 'data/sample_data.dart';
import 'orb/orb_challenges.dart';
import 'orb/orb_style.dart';
import 'voice/k_voice.dart';

export 'data/live_meeting.dart' show CaptureSession, LiveMeeting, LivePhase;
export 'data/sample_data.dart' show CaptureType;

enum Destination { chat, meetings, search, dictionary, customization, insights, settings, transcripts, users }

class AppState extends ChangeNotifier {
  AppState(this._prefs)
      : _themeMode = _prefs.getString(_kTheme) == ThemeMode.light.name ? ThemeMode.light : ThemeMode.dark,
        _collapsed = _prefs.getBool(_kCollapsed) ?? false,
        _acronyms = _loadAcronyms(_prefs),
        _tags = _loadTags(_prefs),
        _kLook = _enum(OrbLook.values, _prefs.getString(_kOrbLook)) ?? OrbLook.fallback,
        _kPalette = (_prefs.getInt(_kOrbPalette) ?? OrbPalette.defaultIndex).clamp(0, OrbPalette.all.length - 1),
        _kEnergy = _prefs.getDouble(_kOrbEnergy) ?? OrbEnergy.balanced.value,
        _kCalm = _prefs.getBool(_kOrbCalm) ?? false,
        _tourSeen = _prefs.getBool(_kTourSeen) ?? false,
        _accentFromOrb = _prefs.getBool(_kAccentFromOrb) ?? true,
        _readAloud = _prefs.getBool(_kReadAloud) ?? true,
        _speed = _enum(KVoiceSpeed.values, _prefs.getString(_kSpeed)) ?? KVoiceSpeed.normal,
        _pitch = _enum(KVoicePitch.values, _prefs.getString(_kPitch)) ?? KVoicePitch.natural,
        _language = kVoiceLanguages.containsKey(_prefs.getString(_kLanguage)) ? _prefs.getString(_kLanguage)! : 'en-GB',
        _unlocked = {for (final n in _prefs.getStringList(_kUnlocked) ?? const <String>[]) ?_enum(OrbLook.values, n)} {
    _checkUnlocks(announce: false);
    if (!isUnlocked(_kLook)) _kLook = OrbLook.fallback;
  }

  static T? _enum<T extends Enum>(List<T> values, String? name) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return null;
  }

  static const _kTheme = 'da.themeMode';
  static const _kCollapsed = 'da.sidebarCollapsed';
  static const _kAcronyms = 'da.acronyms';
  static const _kTags = 'da.meetingTags';
  static const _kTourSeen = 'da.tourSeen';
  static const _kOrbLook = 'da.k.look';
  static const _kOrbPalette = 'da.k.palette';
  static const _kOrbEnergy = 'da.k.energy';
  static const _kOrbCalm = 'da.k.calm';
  static const _kAccentFromOrb = 'da.k.accentFromOrb';
  static const _kReadAloud = 'da.k.readAloud';
  static const _kSpeed = 'da.k.speed';
  static const _kPitch = 'da.k.pitch';
  static const _kLanguage = 'da.k.language';
  static const _kUnlocked = 'da.k.unlockedOrbs';

  final SharedPreferences _prefs;

  static Future<AppState> load() async => AppState(await SharedPreferences.getInstance());

  // Appearance: Dark (default) or Light. An old saved "system" becomes Dark.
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
    _checkUnlocks();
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
    for (final m in [...meetings, ...upcomingMeetings]) {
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

  // K's orb (Your K → Appearance). TODO(backend): store per user.
  OrbLook _kLook;
  OrbLook get kLook => _kLook;
  set kLook(OrbLook l) {
    if (!isUnlocked(l)) return;
    _kLook = l;
    _prefs.setString(_kOrbLook, l.name);
    if (l.bringsOwnStyle) {
      _kPalette = 0; // its own colours
      _prefs.setInt(_kOrbPalette, 0);
    }
    if (l.energy case final e?) {
      _kEnergy = e;
      _prefs.setDouble(_kOrbEnergy, e);
    }
    notifyListeners();
  }

  int _kPalette;
  OrbPalette get kPalette => OrbPalette.all[kPaletteIndex];

  /// "Original colours" that equal a named palette count as that palette,
  /// so each colour pair is shown (and selected) only once.
  int get kPaletteIndex => _kPalette == 0 ? OrbPalette.sameAs(_kLook) : _kPalette;
  set kPaletteIndex(int i) {
    _kPalette = i.clamp(0, OrbPalette.all.length - 1);
    _prefs.setInt(_kOrbPalette, _kPalette);
    notifyListeners();
  }

  /// Motion energy, 0 (calm) … 1 (lively).
  double _kEnergy;
  double get kEnergy => _kEnergy;
  set kEnergy(double v) {
    _kEnergy = v.clamp(0, 1);
    _prefs.setDouble(_kOrbEnergy, _kEnergy);
    notifyListeners();
  }

  /// K's own "Reduce motion" switch (the device setting applies as well).
  bool _kCalm;
  bool get kCalm => _kCalm;
  set kCalm(bool v) {
    _kCalm = v;
    _prefs.setBool(_kOrbCalm, v);
    notifyListeners();
  }

  /// The app's accent (buttons, switches, selection, focus) takes K's orb
  /// colour. Off: black and white. See theme/da_accent.dart.
  bool _accentFromOrb;
  bool get accentFromOrb => _accentFromOrb;
  set accentFromOrb(bool v) {
    _accentFromOrb = v;
    _prefs.setBool(_kAccentFromOrb, v);
    notifyListeners();
  }

  /// The two colours of K's orb as picked (look + palette).
  (Color, Color) get kColors => kPalette.colorsFor(_kLook);

  // K's voice (Your K → Voice).
  bool _readAloud;
  KVoiceSpeed _speed;
  KVoicePitch _pitch;
  String _language;
  KVoiceSettings get voiceSettings => (readAloud: _readAloud, speed: _speed, pitch: _pitch, language: _language);

  set readAloud(bool v) {
    _readAloud = v;
    _prefs.setBool(_kReadAloud, v);
    notifyListeners();
  }

  set voiceSpeed(KVoiceSpeed v) {
    _speed = v;
    _prefs.setString(_kSpeed, v.name);
    notifyListeners();
  }

  set voicePitch(KVoicePitch v) {
    _pitch = v;
    _prefs.setString(_kPitch, v.name);
    notifyListeners();
  }

  set voiceLanguage(String tag) {
    if (!kVoiceLanguages.containsKey(tag)) return;
    _language = tag;
    _prefs.setString(_kLanguage, tag);
    notifyListeners();
  }

  // Orbs to unlock (see orb/orb_challenges.dart). Once unlocked, always unlocked.
  final Set<OrbLook> _unlocked;
  bool isUnlocked(OrbLook l) => OrbChallenge.forLook(l) == null || _unlocked.contains(l);
  int progressOf(OrbChallenge c) => c.progress(meetings: meetings, acronyms: _acronyms);

  OrbChallenge? _newUnlock;

  /// The challenge just completed, once; the shell shows a toast for it.
  OrbChallenge? takeNewUnlock() {
    final c = _newUnlock;
    _newUnlock = null;
    return c;
  }

  void _checkUnlocks({bool announce = true}) {
    var changed = false;
    for (final c in OrbChallenge.values) {
      if (!_unlocked.contains(c.reward) && progressOf(c) >= c.target) {
        _unlocked.add(c.reward);
        changed = true;
        if (announce) _newUnlock = c;
      }
    }
    if (changed) _prefs.setStringList(_kUnlocked, [for (final l in _unlocked) l.name]);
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
  /// Setting it doesn't rebuild; [openMeeting] does.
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
    if (!_tourSeen) _tourStep = 0;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    _tourStep = null;
    _dropCaptures();
    notifyListeners();
  }

  // Product tour (tour/): runs after the first sign-in, until it's finished or
  // skipped, and again from Help. TODO(backend): store "seen" per user.
  bool _tourSeen;
  int? _tourStep;

  /// Index into tourSteps, or null when the tour isn't running.
  int? get tourStep => _tourStep;

  void startTour() => showTourStep(0);

  /// Shows a step, with [page] behind it.
  void showTourStep(int step, {Destination page = Destination.chat}) {
    _tourStep = step;
    _destination = page;
    notifyListeners();
  }

  /// Finished or skipped: back to Chat, and it won't start by itself again.
  void endTour() {
    _tourStep = null;
    _tourSeen = true;
    _prefs.setBool(_kTourSeen, true);
    _destination = Destination.chat;
    notifyListeners();
  }

  // Meetings captured since signing in, newest first: live, being prepared or
  // done. Kept in memory only. TODO(backend): store them with the meetings.
  final List<LiveMeeting> _captures = [];
  List<LiveMeeting> get captures => List.unmodifiable(_captures);

  /// Every meeting for the Meetings page, status and search, newest first.
  List<Meeting> get meetings => [for (final c in _captures) c.meeting, ...pastMeetings];

  /// The capture behind a meeting, if it was captured in this session.
  LiveMeeting? captureOf(String meetingId) {
    for (final c in _captures) {
      if (c.id == meetingId) return c;
    }
    return null;
  }

  /// The meeting K is in right now. K can only be in one at a time.
  LiveMeeting? get liveCapture {
    for (final c in _captures) {
      if (c.phase == LivePhase.live) return c;
    }
    return null;
  }

  LiveMeeting startCapture(CaptureSession s) {
    liveCapture?.stop();
    late final LiveMeeting capture;
    capture = LiveMeeting(s, onPhase: () {
      if (capture.phase == LivePhase.ready) {
        _newRecap = capture;
        _checkUnlocks();
      }
      notifyListeners();
    });
    _captures.insert(0, capture);
    notifyListeners();
    return capture;
  }

  void stopCapture() => liveCapture?.stop();

  /// Takes back a stop while the recap isn't finished, unless K is already in
  /// another meeting.
  void resumeCapture(LiveMeeting c) {
    if (liveCapture == null && _captures.contains(c)) c.resume();
  }

  LiveMeeting? _newRecap;

  /// The captured meeting whose recap just got ready, once; the shell shows a
  /// toast for it.
  LiveMeeting? takeNewRecap() {
    final c = _newRecap;
    _newRecap = null;
    return c;
  }

  void _dropCaptures() {
    for (final c in _captures) {
      c.dispose();
    }
    _captures.clear();
    _newRecap = null;
  }

  @override
  void dispose() {
    _dropCaptures();
    super.dispose();
  }
}

/// Gives widgets access to [AppState] and rebuilds them when it changes.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;

  /// Null outside the app (e.g. a component shown on its own in a test).
  static AppState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()?.notifier;
}
