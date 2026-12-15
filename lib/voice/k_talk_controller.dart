// One spoken conversation with K: listen → think → speak, the four orb
// states. No widgets here; the Talk view (k_talk_view.dart) shows it.
// Behaviour follows the orb prototype's Talk tab:
// - Tap the orb to talk. Tap again while K listens, thinks or speaks to stop.
// - Stopping while listening sends what was heard so far.
// - Stopping while speaking keeps the words shown so far, followed by "…".
// - K's answer appears word by word; with "Read replies aloud" it's spoken too.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../orb/orb_style.dart';
import 'k_voice.dart';

/// K's answer and an optional action K took (same as DaReply in da_chat.dart).
typedef KAnswer = (String text, String? action);

/// A question and K's answer, for the chat history.
typedef KExchange = ({String question, KAnswer answer});

class KTalkController extends ChangeNotifier {
  KTalkController({required this.reply, required this.settings, KVoice? voice}) : voice = voice ?? KVoice.instance;

  /// How K answers. TODO(backend): the chat API.
  final KAnswer Function(String question) reply;

  /// Read when K speaks, so changes in Your K apply right away.
  final KVoiceSettings Function() settings;
  final KVoice voice;

  /// Delay before K answers (the "thinking" state) and per revealed word.
  static const thinkFor = Duration(milliseconds: 900);
  static const perWord = Duration(milliseconds: 240);

  OrbMode _mode = OrbMode.idle;
  OrbMode get mode => _mode;

  /// What the user said or typed. While listening: the words so far.
  String you = '';

  /// What K says. While speaking: the words shown so far.
  String get kText => switch (_mode) {
        OrbMode.speaking => _tokens.take(_shown).join().trimRight(),
        OrbMode.idle => _last,
        _ => '',
      };

  /// The action line of K's last answer ("K will join Q1 planning").
  String? action;

  /// A problem to show, e.g. "Voice input isn't available here".
  String? notice;

  /// False once we know speech input doesn't work here.
  bool micAvailable = true;

  final exchanges = <KExchange>[];

  List<String> _tokens = const [];
  int _shown = 0;
  String _last = '';
  String? _pendingAction;
  int _run = 0; // bumps on every new step; late callbacks of old steps are ignored
  Timer? _timer;
  bool _disposed = false;

  void _set(OrbMode m) {
    _mode = m;
    notifyListeners();
  }

  void _cancelTimers() {
    _timer?.cancel();
    _timer = null;
  }

  /// The orb was tapped.
  Future<void> tapOrb() => _mode == OrbMode.idle ? listen() : stop();

  Future<void> listen() async {
    _cancelTimers();
    unawaited(voice.stopSpeaking());
    final run = ++_run;
    notice = null;
    action = null;
    if (!await voice.initListening()) {
      if (run != _run || _disposed) return;
      micAvailable = false;
      notice = 'Voice input isn’t available here. Type your question instead, K still answers out loud.';
      notifyListeners();
      return;
    }
    if (run != _run || _disposed) return;
    you = '';
    _last = '';
    _set(OrbMode.listening);
    await voice.listen(
      language: settings().language,
      onResult: (words, isFinal) {
        if (run != _run || _mode != OrbMode.listening) return;
        you = words;
        notifyListeners();
        if (isFinal && words.trim().isNotEmpty) _think(words);
      },
      onDone: () {
        if (run != _run || _mode != OrbMode.listening) return;
        if (you.trim().isNotEmpty) {
          _think(you);
        } else {
          notice = 'I didn’t catch that. Tap the orb and try again.';
          _set(OrbMode.idle);
        }
      },
      onError: (error) {
        if (run != _run || _mode != OrbMode.listening) return;
        notice = _errorText(error);
        _set(OrbMode.idle);
      },
    );
  }

  static String _errorText(String error) {
    final e = error.toLowerCase();
    if (e.contains('permission') || e.contains('not-allowed') || e.contains('denied')) {
      return 'K can’t use the microphone. Allow microphone access, or type your question.';
    }
    if (e.contains('no_match') || e.contains('no-speech') || e.contains('timeout')) {
      return 'I didn’t catch that. Tap the orb and try again.';
    }
    return 'Listening stopped because of a problem. Try again, or type your question.';
  }

  /// A typed question or a suggestion.
  void send(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    if (_mode == OrbMode.listening) unawaited(voice.cancelListening());
    unawaited(voice.stopSpeaking());
    _think(t);
  }

  void _think(String question) {
    _cancelTimers();
    final run = ++_run;
    if (_mode == OrbMode.listening) unawaited(voice.stopListening());
    you = question.trim();
    notice = null;
    action = null;
    _last = '';
    _set(OrbMode.thinking);
    _timer = Timer(thinkFor, () {
      if (run == _run) _speak(reply(you));
    });
  }

  void _speak(KAnswer answer) {
    final run = ++_run;
    final (text, act) = answer;
    exchanges.add((question: you, answer: answer));
    _tokens = RegExp(r'\S+\s*').allMatches(text).map((m) => m[0]!).toList();
    _shown = 0;
    _pendingAction = act;
    var revealed = false;
    final s = settings();
    var spoken = !s.readAloud;
    if (s.readAloud) {
      // Never wait forever for the speech engine.
      final cap = perWord * _tokens.length * 3 + const Duration(seconds: 4);
      voice.speak(text, settings: s).timeout(cap, onTimeout: () {}).whenComplete(() {
        if (run != _run) return;
        spoken = true;
        if (revealed) _finish();
      });
    }
    _set(OrbMode.speaking);
    _timer = Timer.periodic(perWord, (t) {
      if (run != _run) return t.cancel();
      _shown++;
      notifyListeners();
      if (_shown >= _tokens.length) {
        t.cancel();
        revealed = true;
        _timer = Timer(const Duration(milliseconds: 450), () {
          if (run == _run && spoken) _finish();
        });
      }
    });
  }

  void _finish() {
    if (_mode != OrbMode.speaking) return;
    _cancelTimers();
    _last = _tokens.join().trimRight();
    action = _pendingAction;
    _set(OrbMode.idle);
  }

  /// Stops whatever K is doing.
  Future<void> stop() async {
    final was = _mode;
    _cancelTimers();
    if (was == OrbMode.listening && you.trim().isNotEmpty) {
      _think(you); // send what was heard so far
      return;
    }
    _run++;
    switch (was) {
      case OrbMode.listening:
        unawaited(voice.cancelListening());
      case OrbMode.speaking:
        unawaited(voice.stopSpeaking());
        final part = _tokens.take(_shown).join().trimRight();
        _last = part.isEmpty ? '' : '$part …';
        action = _pendingAction;
      case OrbMode.thinking:
      case OrbMode.idle:
        break;
    }
    _set(OrbMode.idle);
  }

  /// Status line under the orb (also read out by screen readers).
  String get status => switch (_mode) {
        OrbMode.idle => micAvailable ? 'Tap the orb to talk' : 'Type to talk to K',
        OrbMode.listening => 'Listening… tap to stop',
        OrbMode.thinking => 'Thinking…',
        OrbMode.speaking => 'K is speaking · tap to stop',
      };

  @override
  void dispose() {
    _disposed = true;
    _run++;
    _cancelTimers();
    unawaited(voice.cancelListening());
    unawaited(voice.stopSpeaking());
    super.dispose();
  }
}
