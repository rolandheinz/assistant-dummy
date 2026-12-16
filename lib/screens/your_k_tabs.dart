// Your K → Appearance and Voice: how K looks (orb style, colours, motion),
// how it sounds, and the orbs still to unlock.
// HTML reference: the Customize tab of reference/k-orb-prototype.html.

import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../orb/k_orb.dart';
import '../orb/orb_challenges.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import '../voice/k_voice.dart';
import '../widgets/da_components.dart';

/// What each state means. The same in every look.
const _stateHelp = {
  OrbMode.idle: 'Idle: low energy, slow breathing. Present, but quiet.',
  OrbMode.listening: 'Listening: motion flows inward while you speak.',
  OrbMode.thinking: 'Thinking: faster, looping motion while K works out the answer.',
  OrbMode.speaking: 'Speaking: motion flows outward and follows K’s voice.',
};

// ---------------------------------------------------------------------------
// Appearance
// ---------------------------------------------------------------------------

class KAppearanceTab extends StatefulWidget {
  const KAppearanceTab({super.key});

  @override
  State<KAppearanceTab> createState() => _KAppearanceTabState();
}

class _KAppearanceTabState extends State<KAppearanceTab> {
  /// Null = Auto: the preview cycles through the four states.
  OrbMode? _previewMode;
  int _tick = 0;
  Timer? _cycle;
  OrbFamily? _family;

  @override
  void initState() {
    super.initState();
    _cycle = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (_previewMode == null) setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _cycle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final family = _family ?? app.kLook.family;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _preview(context, app),
      const SizedBox(height: DaSpace.s4),
      DaCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DaHeading('Style', caption: 'Pick a shape, then a style. Only the look changes: listening, thinking and speaking mean the same in every style.'),
          const SizedBox(height: DaSpace.s4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 540,
              child: DaSegmented<OrbFamily>(
                options: [for (final f in OrbFamily.values) (f, f.label, null)],
                value: family,
                onChanged: (f) => setState(() => _family = f),
              ),
            ),
          ),
          const SizedBox(height: DaSpace.s4),
          LayoutBuilder(builder: (context, box) {
            final columns = (box.maxWidth / 190).floor().clamp(2, 4);
            final width = (box.maxWidth - DaSpace.s3 * (columns - 1)) / columns;
            return Wrap(spacing: DaSpace.s3, runSpacing: DaSpace.s3, children: [
              for (final look in family.looks) SizedBox(width: width, child: _LookTile(look: look)),
            ]);
          }),
        ]),
      ),
      const SizedBox(height: DaSpace.s4),
      DaCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DaHeading('Colours', caption: 'A colour pair for every style. ${app.kPalette.label} is selected.'),
          const SizedBox(height: DaSpace.s4),
          Wrap(spacing: DaSpace.s3, runSpacing: DaSpace.s3, children: [
            for (final i in OrbPalette.choicesFor(app.kLook))
              KPaletteSwatch(palette: OrbPalette.all[i], look: app.kLook, selected: i == app.kPaletteIndex, onPress: () => app.kPaletteIndex = i),
          ]),
          const SizedBox(height: DaSpace.s4),
          DaSettingRow(
            title: 'Motion',
            description: 'How lively the orb moves.',
            control: SizedBox(
              width: 300,
              child: DaSegmented<OrbEnergy>(
                options: [for (final e in OrbEnergy.values) (e, e.label, null)],
                value: OrbEnergy.nearest(app.kEnergy),
                onChanged: (e) => app.kEnergy = e.value,
              ),
            ),
          ),
          DaSwitchRow(
            title: 'Use K’s colour in the app',
            description: 'Buttons, switches, selections and the focus ring take K’s colour, in a shade that stays easy to read. Off: black and white.',
            value: app.accentFromOrb,
            onChanged: (v) => app.accentFromOrb = v,
          ),
          DaSwitchRow(
            title: 'Reduce motion',
            description: 'Slower, softer movement. Your device’s reduce-motion setting does this too.',
            value: app.kCalm,
            onChanged: (v) => app.kCalm = v,
          ),
        ]),
      ),
      const SizedBox(height: DaSpace.s4),
      const _Challenges(),
    ]);
  }

  Widget _preview(BuildContext context, AppState app) {
    final c = DaColors.of(context);
    final mode = _previewMode ?? OrbMode.values[_tick % OrbMode.values.length];
    final orb = KOrb(look: app.kLook, palette: app.kPalette, energy: app.kEnergy, calm: app.kCalm, mode: mode, size: 180);
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DaLabel('Your K'),
      const SizedBox(height: DaSpace.s1),
      Text(app.kLook.label, style: DaType.title.copyWith(color: c.textPrimary)),
      Text('${app.kLook.description} ${app.kPalette.label}.', style: DaType.body.copyWith(color: c.textMuted)),
      const SizedBox(height: DaSpace.s4),
      Text('Preview a state', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
      const SizedBox(height: DaSpace.s2),
      Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
        for (final m in <OrbMode?>[null, ...OrbMode.values])
          FButton(
            variant: _previewMode == m ? .secondary : .outline,
            size: .sm,
            mainAxisSize: .min,
            selected: _previewMode == m,
            onPress: () => setState(() => _previewMode = m),
            child: Text(m?.label ?? 'Auto'),
          ),
      ]),
      const SizedBox(height: DaSpace.s2),
      Semantics(
        liveRegion: true,
        child: Text(_stateHelp[mode]!, style: DaType.caption.copyWith(color: c.textMuted)),
      ),
    ]);
    return DaCard(
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 560
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Center(child: orb), const SizedBox(height: DaSpace.s4), info])
            : Row(children: [orb, const SizedBox(width: DaSpace.s8), Expanded(child: info)]),
      ),
    );
  }
}

/// A style to pick. Locked styles show their challenge and progress.
class _LookTile extends StatelessWidget {
  const _LookTile({required this.look});
  final OrbLook look;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    final selected = app.kLook == look;
    final challenge = OrbChallenge.forLook(look);
    final locked = !app.isUnlocked(look);
    final progress = challenge == null ? 0 : app.progressOf(challenge);

    return FTappable(
      semanticsLabel: locked
          ? '${look.label}, locked. ${challenge!.goal}. $progress of ${challenge.target}.'
          : '${look.label}${selected ? ', selected' : ''}. ${look.description}',
      selected: selected,
      onPress: locked
          ? () => showDaToast(context, '${look.shortLabel} unlocks when you ${challenge!.goal[0].toLowerCase()}${challenge.goal.substring(1)}.')
          : () => app.kLook = look,
      builder: (context, variants, _) {
        final hovered = variants.contains(FTappableVariant.hovered) || variants.contains(FTappableVariant.pressed);
        return AnimatedContainer(
          duration: DaMotion.tap,
          padding: const EdgeInsets.all(DaSpace.s3),
          decoration: BoxDecoration(
            color: hovered ? c.bgSunken : c.bgRaised,
            borderRadius: DaRadius.lgAll,
            border: Border.all(color: selected ? c.textPrimary : c.borderSubtle, width: selected ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
              child: locked
                  ? _LockedOrb(look: look, size: 104)
                  : KOrb(look: look, palette: look.bringsOwnStyle ? OrbPalette.original : app.kPalette, mode: OrbMode.speaking, energy: look.energy ?? 0.5, calm: app.kCalm, size: 104, fps: 30),
            ),
            const SizedBox(height: DaSpace.s2),
            Row(children: [
              Expanded(child: Text(look.shortLabel, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary))),
              if (selected) Icon(FLucideIcons.check, size: 16, color: c.textPrimary),
            ]),
            Text(
              locked ? challenge!.goal : look.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DaType.caption.copyWith(color: c.textMuted),
            ),
            if (locked) ...[
              const SizedBox(height: DaSpace.s2),
              DaProgress(progress / challenge!.target, semanticLabel: '$progress of ${challenge.target}'),
              const SizedBox(height: 2),
              Text('$progress of ${challenge.target}', style: DaType.caption.copyWith(color: c.textMuted)),
            ],
          ]),
        );
      },
    );
  }
}

/// A locked style: still, in grey, with a lock badge. (Fading a dark orb
/// on a light card would just turn it grey and muddy.) Still orbs cost
/// nothing per frame.
class _LockedOrb extends StatelessWidget {
  const _LockedOrb({required this.look, required this.size});
  final OrbLook look;
  final double size;

  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final badge = size * 0.34;
    return SizedBox.square(
      dimension: size,
      child: Stack(children: [
        ColorFiltered(colorFilter: _grey, child: KOrb(look: look, size: size, mode: OrbMode.speaking, animate: false)),
        Positioned(
          right: size * 0.08,
          bottom: size * 0.08,
          child: Container(
            width: badge,
            height: badge,
            decoration: BoxDecoration(color: c.bgRaised, shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
            child: Icon(FLucideIcons.lock, size: badge * 0.5, color: c.textPrimary),
          ),
        ),
      ]),
    );
  }
}

/// One colour pair of K's orb to pick. Also used by the tour.
class KPaletteSwatch extends StatelessWidget {
  const KPaletteSwatch({super.key, required this.palette, required this.look, required this.selected, required this.onPress});
  final OrbPalette palette;
  final OrbLook look;
  final bool selected;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final (a, b) = palette.colorsFor(look);
    return FTooltip(
      tipBuilder: (context, _) => Text(palette.label),
      child: FTappable(
        semanticsLabel: '${palette.label}${selected ? ', selected' : ''}',
        selected: selected,
        onPress: onPress,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? c.textPrimary : Colors.transparent, width: 2),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.borderSubtle),
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, a, b, b], stops: const [0, 0.5, 0.5, 1]),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Orbs to unlock": the three challenges with progress.
class _Challenges extends StatelessWidget {
  const _Challenges();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    return DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DaHeading('Orbs to unlock', caption: 'Three styles unlock when your meetings get better. All other styles are yours from the start.'),
        for (final (i, ch) in OrbChallenge.values.indexed)
          Container(
            margin: EdgeInsets.only(top: i == 0 ? DaSpace.s4 : 0),
            padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
            decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
            child: Builder(builder: (context) {
              final unlocked = app.isUnlocked(ch.reward);
              final p = app.progressOf(ch);
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                unlocked ? KOrb(look: ch.reward, palette: app.kPalette, size: 56, animate: false) : _LockedOrb(look: ch.reward, size: 56),
                const SizedBox(width: DaSpace.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text('${ch.title}: ${ch.reward.shortLabel}', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                      unlocked
                          ? const DaChip('Unlocked', tone: DaChipTone.muted, icon: FLucideIcons.lockOpen)
                          : const DaChip('Locked', tone: DaChipTone.muted, icon: FLucideIcons.lock),
                    ]),
                    Text(ch.goal, style: DaType.caption.copyWith(color: c.textMuted)),
                    if (!unlocked) ...[
                      const SizedBox(height: DaSpace.s2),
                      DaProgress(p / ch.target, semanticLabel: '${ch.title}: $p of ${ch.target}'),
                      const SizedBox(height: 2),
                      Text('$p of ${ch.target} ${ch.unit}', style: DaType.caption.copyWith(color: c.textMuted)),
                    ],
                  ]),
                ),
                if (unlocked && app.kLook != ch.reward) ...[
                  const SizedBox(width: DaSpace.s2),
                  FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: () => app.kLook = ch.reward, child: const Text('Use it')),
                ],
              ]);
            }),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Voice
// ---------------------------------------------------------------------------

class KVoiceTab extends StatefulWidget {
  const KVoiceTab({super.key});

  @override
  State<KVoiceTab> createState() => _KVoiceTabState();
}

class _KVoiceTabState extends State<KVoiceTab> {
  bool _playing = false;
  int _run = 0;

  Future<void> _play(AppState app) async {
    if (_playing) {
      _run++;
      setState(() => _playing = false);
      await KVoice.instance.stopSpeaking();
      return;
    }
    final run = ++_run;
    setState(() => _playing = true);
    final s = app.voiceSettings;
    await KVoice.instance
        .speak('Hi, I’m K. This is how I sound at the speed and pitch you picked.', settings: (readAloud: true, speed: s.speed, pitch: s.pitch, language: s.language))
        .timeout(const Duration(seconds: 12), onTimeout: () {});
    if (mounted && run == _run) setState(() => _playing = false);
  }

  @override
  void dispose() {
    if (_playing) unawaited(KVoice.instance.stopSpeaking());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    final v = app.voiceSettings;
    return DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          KOrb(look: app.kLook, palette: app.kPalette, energy: app.kEnergy, calm: app.kCalm, mode: _playing ? OrbMode.speaking : OrbMode.idle, size: 72, fps: 30),
          const SizedBox(width: DaSpace.s4),
          Expanded(child: DaHeading('Hear K', caption: _playing ? 'K is speaking…' : 'Play a sample to hear your settings.')),
          FButton(
            variant: .outline,
            mainAxisSize: .min,
            onPress: () => _play(app),
            prefix: Icon(_playing ? FLucideIcons.square : FLucideIcons.play),
            child: Text(_playing ? 'Stop' : 'Play sample'),
          ),
        ]),
        const SizedBox(height: DaSpace.s2),
        DaSwitchRow(
          title: 'Read replies aloud',
          description: 'In Talk to K, K says its answers out loud. Off: text only.',
          value: v.readAloud,
          onChanged: (on) => app.readAloud = on,
        ),
        DaSettingRow(
          title: 'Speed',
          control: SizedBox(
            width: 300,
            child: DaSegmented<KVoiceSpeed>(options: [for (final e in KVoiceSpeed.values) (e, e.label, null)], value: v.speed, onChanged: (e) => app.voiceSpeed = e),
          ),
        ),
        DaSettingRow(
          title: 'Pitch',
          control: SizedBox(
            width: 300,
            child: DaSegmented<KVoicePitch>(options: [for (final e in KVoicePitch.values) (e, e.label, null)], value: v.pitch, onChanged: (e) => app.voicePitch = e),
          ),
        ),
        DaSettingRow(
          title: 'Language',
          description: 'K listens and speaks in this language.',
          control: SizedBox(
            width: 200,
            child: FSelect<String>(
              items: {for (final e in kVoiceLanguages.entries) e.value: e.key},
              control: .managed(initial: v.language, onChange: (tag) => app.voiceLanguage = tag ?? v.language),
            ),
          ),
        ),
        const SizedBox(height: DaSpace.s3),
        Text(
          'K uses your device’s voices, so it sounds a little different on each device. Talking to K needs microphone access; in browsers it works in Chrome, Edge and Safari.',
          style: DaType.caption.copyWith(color: c.textMuted),
        ),
      ]),
    );
  }
}
