// App shell: collapsible sidebar, profile menu, phone drawer, optional right panel.
// HTML reference: sidebar + profile menu in reference/digital-assistant-clickdummy.html
//
// Layout
//   >= 1180 px : sidebar (240 / 72 collapsed) | content | right panel 340
//   760–1179   : sidebar | content; right panel opens as an end drawer
//   <  760     : app bar (menu · wordmark · calendar) + drawers; one column

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme/da_tokens.dart';
import '../tour/tour_steps.dart';
import 'da_components.dart';
import 'da_dialogs.dart';

class _NavDef {
  const _NavDef(this.destination, this.icon, this.label, {this.count, this.spot});
  final Destination destination;
  final IconData icon;
  final String label;
  final int? count;

  /// Set if the tour stops here.
  final TourSpot? spot;
}

// Sidebar order: the everyday places. Add new ones above Your K, which stays
// last. Occasional tools (Search, Transcript status, Settings, User
// management) live in the profile menu.
const _nav = [
  _NavDef(Destination.chat, FLucideIcons.messageSquare, 'Chat'),
  _NavDef(Destination.meetings, FLucideIcons.video, 'Meetings', count: 2, spot: TourSpot.meetings),
  _NavDef(Destination.dictionary, FLucideIcons.bookA, 'Dictionary', spot: TourSpot.dictionary),
  _NavDef(Destination.insights, FLucideIcons.chartColumn, 'Data Insights'),
  _NavDef(Destination.customization, FLucideIcons.slidersHorizontal, 'Your K', spot: TourSpot.yourK),
];

/// Wraps a screen with the sidebar and (optionally) a right panel.
class DaShell extends StatefulWidget {
  const DaShell({super.key, required this.body, this.panel, this.panelLabel = 'Calendar'});

  final Widget body;

  /// Calendar or past-meetings panel. Docked on wide screens, end drawer otherwise.
  final Widget? panel;
  final String panelLabel;

  /// Opens the right panel when it's a drawer. Screens call this from their
  /// "Calendar" / "Past meetings" button.
  static void openPanel(BuildContext context) =>
      context.findAncestorStateOfType<_DaShellState>()?._scaffold.currentState?.openEndDrawer();

  /// True when the panel is docked (no need for a "Calendar" button).
  static bool panelDocked(BuildContext context) => MediaQuery.sizeOf(context).width >= DaLayout.breakpointPanel;

  /// Header button that opens the right panel ("Calendar" / "Past meetings")
  /// on tablets. Null when the panel is docked (desktop) or on phones, where
  /// the top bar has its own button.
  static Widget? panelButton(BuildContext context) {
    final shell = context.findAncestorWidgetOfExactType<DaShell>();
    if (shell?.panel == null || panelDocked(context) || DaLayout.isCompact(context)) return null;
    return TourTarget(
      spot: TourSpot.calendar,
      child: FButton(
        variant: .outline,
        mainAxisSize: .min,
        onPress: () => openPanel(context),
        prefix: const Icon(FLucideIcons.calendar),
        child: Text(shell!.panelLabel),
      ),
    );
  }

  @override
  State<DaShell> createState() => _DaShellState();
}

class _DaShellState extends State<DaShell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  /// Phones: the tour opens the drawer for stops in the sidebar and closes it after.
  bool _tourDrawer = false;

  void _syncTourDrawer(bool open) {
    if (open == _tourDrawer) return;
    _tourDrawer = open;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) open ? _scaffold.currentState?.openDrawer() : _scaffold.currentState?.closeDrawer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final compact = DaLayout.isCompact(context);
    final docked = w >= DaLayout.breakpointPanel;
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);

    // The recap of a captured meeting is ready. Not if the user is looking at
    // it: there the recap replaces the progress bar.
    if (app.takeNewRecap() case final m?) {
      if (app.destination != Destination.meetings || app.meetingId != m.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showDaToast(context, 'The recap of “${m.title}” is ready', actionLabel: 'Open recap', onAction: () => app.openMeeting(m.id));
        });
      }
    } else
    // A challenge was just completed (e.g. the 5th acronym): celebrate it
    // after this frame. takeNewUnlock() hands it out only once.
    if (app.takeNewUnlock() case final ch?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDaToast(context, 'New orb unlocked: ${ch.reward.label}', actionLabel: 'Use it', onAction: () {
          app.kLook = ch.reward;
          app.goTo(Destination.customization);
        });
      });
    }

    final tour = app.tourStep;
    _syncTourDrawer(compact && tour != null && tourSteps[tour].inSidebar);

    final panel = widget.panel == null
        ? null
        : Container(
            width: DaLayout.sidePanelWidth,
            decoration: BoxDecoration(color: c.bgRaised, border: Border(left: BorderSide(color: c.borderSubtle))),
            child: SafeArea(left: false, child: widget.panel!),
          );

    if (compact) {
      return Scaffold(
        key: _scaffold,
        appBar: AppBar(
          // Own menu button: Forui icon + tooltip instead of Material's default.
          leading: Center(
            child: DaIconButton(icon: FLucideIcons.menu, tooltip: 'Open menu', onPress: () => _scaffold.currentState?.openDrawer()),
          ),
          title: _Wordmark(style: DaType.wordmark.copyWith(fontSize: 17, color: c.textPrimary), onPress: () => AppStateScope.of(context).goTo(Destination.chat)),
          centerTitle: true,
          actions: [
            if (widget.panel != null)
              TourTarget(
                spot: TourSpot.calendar,
                child: DaIconButton(
                  icon: FLucideIcons.calendar,
                  tooltip: 'Show ${widget.panelLabel.toLowerCase()}',
                  onPress: () => _scaffold.currentState?.openEndDrawer(),
                ),
              ),
            const SizedBox(width: DaSpace.s2),
          ],
          shape: Border(bottom: BorderSide(color: c.borderSubtle)),
        ),
        drawer: Drawer(width: 280, child: _Sidebar(collapsed: false, inDrawer: true)),
        endDrawer: panel == null ? null : Drawer(width: DaLayout.sidePanelWidth, child: widget.panel!),
        body: widget.body,
      );
    }

    final collapsed = app.sidebarCollapsed;
    return Scaffold(
      key: _scaffold,
      endDrawer: (!docked && panel != null) ? Drawer(width: DaLayout.sidePanelWidth, child: widget.panel!) : null,
      body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : DaMotion.enter,
          curve: DaMotion.curve,
          width: collapsed ? DaLayout.sidebarCollapsedWidth : DaLayout.sidebarWidth,
          decoration: BoxDecoration(color: c.bgRaised, border: Border(right: BorderSide(color: c.borderSubtle))),
          child: _Sidebar(collapsed: collapsed),
        ),
        Expanded(child: widget.body),
        if (docked && panel != null) TourTarget(spot: TourSpot.calendar, child: panel),
      ]),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.collapsed, this.inDrawer = false});
  final bool collapsed;
  final bool inDrawer;

  Widget _tourStop(TourSpot? spot, Widget child) => spot == null ? child : TourTarget(spot: spot, child: child);

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    return SafeArea(
      right: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: collapsed ? DaSpace.s3 : DaSpace.s4, vertical: DaSpace.s5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Wordmark + collapse button
          SizedBox(
            height: 40,
            child: Row(mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween, children: [
              if (!collapsed)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: DaSpace.s2),
                    child: _Wordmark(
                      style: DaType.wordmark.copyWith(color: c.textPrimary),
                      onPress: () {
                        app.goTo(Destination.chat);
                        if (inDrawer) Navigator.of(context).pop();
                      },
                    ),
                  ),
                ),
              if (!inDrawer)
                DaIconButton(
                  icon: FLucideIcons.panelLeft,
                  tooltip: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
                  onPress: app.toggleSidebar,
                ),
            ]),
          ),
          const SizedBox(height: DaSpace.s5),
          // Capture meeting: always one click away, on every screen.
          TourTarget(spot: TourSpot.capture, child: _CaptureButton(collapsed: collapsed, inDrawer: inDrawer)),
          // Divider: the button is an action, not a destination.
          const FDivider(style: .delta(padding: .value(EdgeInsets.symmetric(vertical: DaSpace.s4)))),
          for (final n in _nav)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _tourStop(
                n.spot,
                _NavItem(
                  def: n,
                  collapsed: collapsed,
                  selected: app.destination == n.destination,
                  onTap: () {
                    app.goTo(n.destination);
                    if (inDrawer) Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          const Spacer(),
          TourTarget(spot: TourSpot.profile, child: _ProfileMenu(collapsed: collapsed)),
        ]),
      ),
    );
  }
}

/// Neutral "Capture meeting" button at the top of the sidebar. Icon only
/// (with tooltip) when the sidebar is collapsed.
class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.collapsed, required this.inDrawer});
  final bool collapsed;
  final bool inDrawer;

  void _capture(BuildContext context) {
    // Use the navigator's context: the drawer (and this widget) goes away
    // when it closes, but the dialog and toast still need a context.
    final stable = Navigator.of(context).context;
    if (inDrawer) Navigator.of(context).pop();
    captureMeeting(stable);
  }

  @override
  Widget build(BuildContext context) {
    const icon = FLucideIcons.circleDot;
    // Neutral outline button, so it reads as an action that's always there,
    // not as a destination.
    if (collapsed) {
      return Center(
        child: DaIconButton(icon: icon, tooltip: 'Capture meeting', variant: .outline, onPress: () => _capture(context)),
      );
    }
    return FButton(
      variant: .outline,
      onPress: () => _capture(context),
      prefix: const Icon(icon),
      // Flexible: Forui lays the label out in a plain Row, so let it ellipsize.
      child: const Flexible(child: Text('Capture meeting', overflow: TextOverflow.ellipsis)),
    );
  }
}

/// Navigation entry. Expanded: Forui [FSidebarItem] with an optional count.
/// Collapsed: icon button with a tooltip and a dot for new items.
class _NavItem extends StatelessWidget {
  const _NavItem({required this.def, required this.collapsed, required this.selected, required this.onTap});
  final _NavDef def;
  final bool collapsed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final label = def.count != null ? '${def.label}, ${def.count} new' : def.label;
    final Widget item;
    if (collapsed) {
      item = Stack(alignment: Alignment.center, children: [
        DaIconButton(icon: def.icon, tooltip: def.label, selected: selected, onPress: onTap),
        if (def.count != null)
          Positioned(
            top: 6,
            right: 6,
            child: IgnorePointer(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.bgRaised, width: 2)),
              ),
            ),
          ),
      ]);
    } else {
      item = FSidebarItem(
        // The selected item's icon takes the accent (K's colour).
        icon: Icon(def.icon, color: selected ? c.primary : null),
        label: Row(children: [
          Expanded(child: Text(def.label, overflow: TextOverflow.ellipsis)),
          if (def.count != null) DaCount(def.count!),
        ]),
        selected: selected,
        onPress: onTap,
      );
    }
    return Semantics(selected: selected, button: true, label: label, excludeSemantics: true, child: item);
  }
}

/// Profile menu, in groups: Search · Transcript status | Settings · User
/// management | Golden meeting rules · Help · Legal | Appearance | Sign out.
/// Forui [FPopover] with [FItem] rows (it also holds the appearance picker,
/// which a plain menu can't).
class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    final name = Text('Mara Köhler', overflow: TextOverflow.ellipsis, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary));
    return FPopover(
      popoverAnchor: Alignment.bottomLeft,
      childAnchor: Alignment.topLeft,
      semanticsLabel: 'Profile menu',
      popoverBuilder: (context, controller) {
        void run(VoidCallback action) {
          controller.hide();
          action();
        }

        return SizedBox(
          width: 280,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DaSpace.s4, DaSpace.s3, DaSpace.s4, DaSpace.s3),
              child: Row(children: [
                const DaInitials('MK'),
                const SizedBox(width: DaSpace.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    name,
                    Text('mara@company.com', overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                  ]),
                ),
              ]),
            ),
            const FDivider(style: .delta(padding: .value(EdgeInsets.zero))),
            FItemGroup(children: [
              FItem(prefix: const Icon(FLucideIcons.search), title: const Text('Search meetings'), onPress: () => run(() => app.goTo(Destination.search))),
              FItem(prefix: const Icon(FLucideIcons.fileClock), title: const Text('Transcript status'), onPress: () => run(() => app.goTo(Destination.transcripts))),
            ]),
            const FDivider(style: .delta(padding: .value(EdgeInsets.zero))),
            FItemGroup(children: [
              FItem(prefix: const Icon(FLucideIcons.settings), title: const Text('Settings'), onPress: () => run(() => app.goTo(Destination.settings))),
              FItem(prefix: const Icon(FLucideIcons.users), title: const Text('User management'), onPress: () => run(() => app.goTo(Destination.users))),
            ]),
            const FDivider(style: .delta(padding: .value(EdgeInsets.zero))),
            FItemGroup(children: [
              FItem(prefix: const Icon(FLucideIcons.star), title: const Text('Golden meeting rules'), onPress: () => run(() => showGoldenRulesDialog(context))),
              FItem(prefix: const Icon(FLucideIcons.circleQuestionMark), title: const Text('Help'), onPress: () => run(() => showHelpDialog(context))),
              FItem(prefix: const Icon(FLucideIcons.scale), title: const Text('Legal'), onPress: () => run(() => showLegalDialog(context))),
            ]),
            const FDivider(style: .delta(padding: .value(EdgeInsets.zero))),
            const Padding(
              padding: EdgeInsets.fromLTRB(DaSpace.s4, DaSpace.s3, DaSpace.s4, DaSpace.s3),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                DaLabel('Appearance'),
                SizedBox(height: DaSpace.s2),
                AppearancePicker(),
              ]),
            ),
            const FDivider(style: .delta(padding: .value(EdgeInsets.zero))),
            FItemGroup(children: [
              FItem(prefix: const Icon(FLucideIcons.logOut), title: const Text('Sign out'), onPress: () => run(app.signOut)),
            ]),
          ]),
        );
      },
      builder: (context, controller, _) {
        if (collapsed) {
          return Center(
            child: FTooltip(
              tipBuilder: (_, _) => const Text('Mara Köhler'),
              child: FButton.raw(
                variant: .ghost,
                semanticsLabel: 'Mara Köhler, profile menu',
                onPress: controller.toggle,
                child: const Padding(padding: EdgeInsets.all(6), child: DaInitials('MK')),
              ),
            ),
          );
        }
        return FButton.raw(
          variant: .outline,
          semanticsLabel: 'Mara Köhler, profile menu',
          onPress: controller.toggle,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              const DaInitials('MK'),
              const SizedBox(width: DaSpace.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  name,
                  Text('Product manager', overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                ]),
              ),
              Icon(FLucideIcons.ellipsis, size: 18, color: c.textMuted),
            ]),
          ),
        );
      },
    );
  }
}

/// Light / Dark (Dark is the default). Used in Settings and the profile menu.
class AppearancePicker extends StatelessWidget {
  const AppearancePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    return DaSegmented<ThemeMode>(
      options: const [
        (ThemeMode.light, 'Light', FLucideIcons.sun),
        (ThemeMode.dark, 'Dark', FLucideIcons.moon),
      ],
      value: app.themeMode,
      onChanged: (m) => app.themeMode = m,
    );
  }
}

/// The "Digital Assistant" wordmark. Tapping it goes to Chat, the start
/// screen (like a logo linking home).  (HTML: a.wordmark href="#chat")
class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.style, required this.onPress});
  final TextStyle style;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => FTappable(
        semanticsLabel: 'Digital Assistant, go to Chat',
        onPress: onPress,
        builder: (context, variants, _) => Text(
          'Digital Assistant',
          overflow: TextOverflow.clip,
          softWrap: false,
          style: style.copyWith(
            decoration: variants.contains(FTappableVariant.hovered) ? TextDecoration.underline : null,
            decorationColor: style.color,
          ),
        ),
      );
}
