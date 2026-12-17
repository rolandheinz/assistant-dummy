// A meeting K is capturing right now: the live transcript while people speak,
// then the progress while K prepares the meeting information, then the recap.
// HTML: "Live meeting" in the click dummy.
//
// PROTOTYPE: there is no meeting bot yet. [LiveMeeting] plays a sample
// conversation and fakes the progress. TODO(backend): remove the two timers
// and call [LiveMeeting.hear] for every caption from the streaming speech
// recognition, and [LiveMeeting.prepared] with the real progress.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../widgets/da_components.dart' show MeetingStatus;
import 'sample_data.dart';

/// What the user entered in "Capture a meeting".
class CaptureSession {
  CaptureSession(this.title, this.type, {required this.link, this.password});
  final String title;
  final CaptureType type;
  final String link;

  /// Only for [CaptureType.secret].
  final String? password;
}

enum LivePhase {
  /// K is in the meeting and writes down what people say.
  live,

  /// The user stopped. K prepares the recap.
  preparing,

  /// The recap is ready.
  ready,
}

/// What K does after the user stops, in order. [until] is the progress at
/// which the step is done.
enum PrepareStep {
  transcript('Finishing the transcript', 0.3),
  summary('Writing the summary', 0.6),
  actions('Finding decisions and action items', 0.9),
  quality('Checking the meeting quality', 1);

  const PrepareStep(this.label, this.until);
  final String label;
  final double until;

  static PrepareStep at(double progress) => values.firstWhere((s) => progress < s.until, orElse: () => values.last);
}

class LiveMeeting extends ChangeNotifier {
  LiveMeeting(this.session, {this.onPhase}) : startedAt = DateTime.now() {
    _run();
  }

  final CaptureSession session;
  final DateTime startedAt;

  /// Called when [phase] changes. Lines and progress only notify listeners of
  /// this object, so the whole app doesn't rebuild for every word.
  final VoidCallback? onPhase;

  late final String id = 'live-${startedAt.microsecondsSinceEpoch}';
  String get title => session.title;

  LivePhase _phase = LivePhase.live;
  LivePhase get phase => _phase;

  final List<TranscriptLine> _lines = [];
  bool _lineOpen = false;

  /// Everything said so far, oldest first. While [speaker] isn't null, the
  /// last line is still growing.
  List<TranscriptLine> get lines => List.unmodifiable(_lines);

  /// Who is speaking right now, or null when nobody is.
  String? get speaker => _phase == LivePhase.live && _lineOpen ? _lines.last.speaker : null;

  /// The last finished line, for screen readers (they shouldn't hear every word).
  TranscriptLine? get lastFinished => _lines.length < (_lineOpen ? 2 : 1) ? null : _lines[_lines.length - (_lineOpen ? 2 : 1)];

  DateTime? _stoppedAt;
  Duration get elapsed => (_stoppedAt ?? DateTime.now()).difference(startedAt);

  /// mm:ss, or h:mm:ss from an hour on.
  static String clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  /// [who] said [text]. Until [done], the same line is replaced as the speech
  /// recognition hears more.
  void hear(String who, String text, {bool done = true}) {
    if (_phase != LivePhase.live) return;
    if (_lineOpen) {
      _lines.last = TranscriptLine(_lines.last.time, who, text);
    } else {
      _lines.add(TranscriptLine(clock(elapsed), who, text));
    }
    _lineOpen = !done;
    notifyListeners();
  }

  /// K leaves the meeting and starts on the recap.
  void stop() {
    if (_phase != LivePhase.live) return;
    _stoppedAt = DateTime.now();
    _progress = 0;
    _setPhase(LivePhase.preparing);
  }

  /// Takes back [stop], as long as the recap isn't finished.
  void resume() {
    if (_phase != LivePhase.preparing) return;
    _stoppedAt = null;
    _setPhase(LivePhase.live);
  }

  double _progress = 0;

  /// 0 … 1 while [LivePhase.preparing].
  double get progress => _progress;
  PrepareStep get step => PrepareStep.at(_progress);

  /// The recap is [value] (0 … 1) done.
  void prepared(double value) {
    if (_phase != LivePhase.preparing) return;
    _progress = value.clamp(0, 1);
    _progress >= 1 ? _setPhase(LivePhase.ready) : notifyListeners();
  }

  void _setPhase(LivePhase p) {
    _phase = p;
    _run();
    notifyListeners();
    onPhase?.call();
  }

  // --- Prototype: sample conversation and fake progress -------------------

  static const _wordEvery = Duration(milliseconds: 240);
  static const _prepareEvery = Duration(milliseconds: 200);

  /// How long preparing takes in the prototype (about 5 minutes for real).
  static const prepareTime = Duration(seconds: 12);

  Timer? _timer;
  int _said = 0; // finished sample lines
  int _word = 0; // words of the current line
  int _pause = 6; // ticks of silence before the next line

  void _run() {
    _timer?.cancel();
    _timer = switch (_phase) {
      LivePhase.live => Timer.periodic(_wordEvery, (_) => _speak()),
      LivePhase.preparing => Timer.periodic(_prepareEvery, (_) => prepared(_progress + _prepareEvery.inMilliseconds / prepareTime.inMilliseconds)),
      LivePhase.ready => null,
    };
  }

  void _speak() {
    if (_said >= sampleConversation.length) return notifyListeners(); // silence; the clock still runs
    if (_pause > 0) {
      _pause--;
      return notifyListeners();
    }
    final line = sampleConversation[_said];
    final words = line.text.split(' ');
    _word++;
    final done = _word >= words.length;
    hear(line.speaker, words.take(_word).join(' '), done: done);
    if (done) {
      _said++;
      _word = 0;
      _pause = 4;
    }
  }

  // --- The meeting for lists, recap, search and status --------------------

  late final Map<int, ActionItem> _actions = {};

  Meeting? _recap;

  /// This capture as a meeting: Recording, then Processing, then Transcribed
  /// with everything K took from what was said until the user stopped.
  Meeting get meeting {
    if (_phase == LivePhase.ready) return _recap ??= _build();
    return _build();
  }

  Meeting _build() {
    final ready = _phase == LivePhase.ready;
    final heard = sampleConversation.take(_said).toList();
    final spoke = {for (final l in _lines) l.speaker};
    final notes = [for (final l in heard) ?l.note];
    return Meeting(
      id: id,
      title: title,
      start: startedAt,
      end: _stoppedAt ?? DateTime.now(),
      where: 'Video call',
      type: session.type,
      status: switch (_phase) {
        LivePhase.live => MeetingStatus.recording,
        LivePhase.preparing => MeetingStatus.processing,
        LivePhase.ready => MeetingStatus.transcribed,
      },
      attendees: sampleCallAttendees,
      facts: ready && notes.isNotEmpty ? MeetingFacts(agenda: false, speakers: spoke.length, ownersAssigned: true) : null,
      summary: !ready
          ? null
          : notes.isNotEmpty
              ? notes.join(' ')
              : _lines.isEmpty
                  ? 'Nobody spoke before the capture was stopped, so there is nothing to summarise.'
                  : 'The capture was stopped right after the meeting started, so there isn’t enough to summarise. The transcript has what was said.',
      decisions: [if (ready) for (final l in heard) ?l.decision],
      openQuestions: [if (ready) for (final l in heard) ?l.question],
      actions: [
        if (ready)
          for (final (i, l) in heard.indexed)
            if (l.action case (final what, final who, final due)) _actions[i] ??= ActionItem(what, who, due, label: 'Not started'),
      ],
      // A sentence cut off by stopping ends with "…".
      transcript: [
        for (final (i, l) in _lines.indexed)
          _lineOpen && i == _lines.length - 1 ? TranscriptLine(l.time, l.speaker, '${l.text}…') : l,
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
