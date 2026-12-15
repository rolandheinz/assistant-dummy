// Orbs to unlock (gamification). Three looks start locked; each one unlocks
// when the user reaches a goal that also makes their meetings better. Every
// other look is free from the start.
//
// Progress is computed from data the app already has. Once reached, a look
// stays unlocked (AppState persists it), even if the progress later drops.
// TODO(backend): compute progress on the server from all of the user's
// meetings, not only the sample data on this device.

import '../data/acronym.dart';
import '../data/sample_data.dart';
import 'orb_style.dart';

enum OrbChallenge {
  agendaStreak(OrbLook.nebula, 'Agenda streak', 'Share an agenda in 10 meetings in a row', 10, 'meetings in a row with an agenda'),
  goodMeetings(OrbLook.mercury, 'Good meetings', 'Have 3 meetings rated Good', 3, 'meetings rated Good'),
  wordCollector(OrbLook.gyro, 'Word collector', 'Teach K 5 acronyms of your own', 5, 'acronyms added');

  const OrbChallenge(this.reward, this.title, this.goal, this.target, this.unit);

  /// The look this challenge unlocks.
  final OrbLook reward;
  final String title;

  /// What to do, e.g. "Share an agenda in 10 meetings in a row".
  final String goal;
  final int target;

  /// Progress noun: "3 of 10 meetings in a row with an agenda".
  final String unit;

  /// The challenge that unlocks [look], or null if it's free.
  static OrbChallenge? forLook(OrbLook look) {
    for (final c in values) {
      if (c.reward == look) return c;
    }
    return null;
  }

  /// Progress towards [target] (never above it).
  int progress({required List<Meeting> meetings, required List<Acronym> acronyms}) {
    final value = switch (this) {
      // Newest first; count until the first meeting without an agenda.
      agendaStreak => () {
          final rated = meetings.where((m) => m.facts != null).toList()..sort((a, b) => b.start.compareTo(a.start));
          var n = 0;
          for (final m in rated) {
            if (!m.facts!.agenda) break;
            n++;
          }
          return n;
        }(),
      goodMeetings => meetings.where((m) => m.qualityRating == 'Good').length,
      // The examples K starts with don't count.
      wordCollector => acronyms.where((a) => !a.id.startsWith('sample-')).length,
    };
    return value.clamp(0, target);
  }
}
