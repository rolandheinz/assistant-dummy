// The product tour: what K shows, in which order, and where.
// To add a stop: add a TourSpot, wrap the widget in TourTarget(spot: …) and
// add a TourStep below. The overlay (tour_overlay.dart) does the rest.

import 'package:flutter/widgets.dart';

import '../app_state.dart';

/// Places in the UI the tour can point at.
enum TourSpot { calendar, composer, capture, meetings, dictionary, yourK, profile }

class TourStep {
  const TourStep(this.title, this.body, {this.spot, this.destination = Destination.chat, this.inSidebar = false, this.pickColour = false});
  final String title;
  final String body;

  /// Null: a centred card with the big orb (welcome and finish).
  final TourSpot? spot;

  /// The page behind the step. Phones stay on Chat, as the drawer covers it.
  final Destination destination;

  /// The spot is in the sidebar, so phones open the drawer for this step.
  final bool inSidebar;

  /// Shows K's colours to pick from, right in the card.
  final bool pickColour;
}

// TODO(backend): the name comes from the signed-in user.
const tourSteps = [
  TourStep('Hi Mara, I’m K', 'I join your meetings, take notes and remind you of your action items. Shall I show you around? It takes about a minute.'),
  TourStep('Your day', 'Your meetings for today and tomorrow are here. Press Send K on one and I’ll join it, take notes and write the recap.', spot: TourSpot.calendar),
  TourStep('Ask me about your meetings', 'For example “What do I still need to do?”. If you’d rather talk, press the sound wave next to Send.', spot: TourSpot.composer),
  TourStep('Capture a meeting right now', 'For a meeting that isn’t in your calendar. This button is on every screen.', spot: TourSpot.capture, inSidebar: true),
  TourStep('Find every meeting', 'Read along while I’m in a meeting. Afterwards you’ll find the summary, decisions, action items and transcript here.', spot: TourSpot.meetings, destination: Destination.meetings, inSidebar: true),
  TourStep('Teach me your acronyms', 'Add the terms your company uses, so I get them right in every transcript.', spot: TourSpot.dictionary, destination: Destination.dictionary, inSidebar: true),
  TourStep('Make me yours', 'Pick a colour and see what changes. My look, my voice and your recap settings are here too.', spot: TourSpot.yourK, destination: Destination.customization, inSidebar: true, pickColour: true),
  TourStep('Everything else', 'Search, transcript status, settings and help. You can take this tour again from Help.', spot: TourSpot.profile, inSidebar: true),
  TourStep('You’re all set', 'Ask me something, or send me to your next meeting.'),
];

/// Marks [child] as the place a tour step points at.
class TourTarget extends StatefulWidget {
  const TourTarget({super.key, required this.spot, required this.child});
  final TourSpot spot;
  final Widget child;

  static final _spots = <TourSpot, BuildContext>{};

  /// Where [spot] is on screen now, or null if it isn't shown.
  static Rect? rectOf(TourSpot spot) {
    final box = _spots[spot]?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  @override
  void initState() {
    super.initState();
    TourTarget._spots[widget.spot] = context;
  }

  @override
  void dispose() {
    // The next page's target may have registered already: keep that one.
    if (identical(TourTarget._spots[widget.spot], context)) TourTarget._spots.remove(widget.spot);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
