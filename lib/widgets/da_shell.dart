// App shell: collapsible sidebar, profile menu, phone drawer, optional right panel.
// HTML reference: sidebar + profile menu in reference/digital-assistant-clickdummy.html
//
// Layout
//   >= 1180 px : sidebar (240 / 72 collapsed) | content | right panel 340
//   760–1179   : sidebar | content; right panel opens as an end drawer
//   <  760     : app bar (menu · wordmark · calendar) + drawers; one column

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme/da_tokens.dart';
import 'da_components.dart';
import 'da_dialogs.dart';

class _NavDef {
  const _NavDef(this.destination, this.icon, this.label, {this.count});
  final Destination destination;
  final IconData icon;
  final String label;
  final int? count;
}

const _nav = [
  _NavDef(Destination.chat, Icons.chat_bubble_outline_rounded, 'Chat with K'),
  _NavDef(Destination.meetings, Icons.videocam_outlined, 'Meetings', count: 2),
  _NavDef(Destination.acronyms, Icons.translate_rounded, 'Acronyms'),
  _NavDef(Destination.customization, Icons.tune_rounded, 'Customization'),
  _NavDef(Destination.insights, Icons.bar_chart_rounded, 'Data Insights'),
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

  @override
  State<DaShell> createState() => _DaShellState();
}

class _DaShellState extends State<DaShell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final compact = w < DaLayout.breakpointCompact;
    final docked = w >= DaLayout.breakpointPanel;
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);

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
          title: Text('Digital Assistant', style: DaType.wordmark.copyWith(fontSize: 17, color: c.textPrimary)),
          centerTitle: true,
          actions: [
            if (widget.panel != null)
              IconButton(
                tooltip: 'Show ${widget.panelLabel.toLowerCase()}',
                icon: const Icon(Icons.calendar_today_outlined),
                onPressed: () => _scaffold.currentState?.openEndDrawer(),
              ),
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
        if (docked && panel != null) panel,
      ]),
    );
  }
}

/// Icon buttons in the sidebar: 44 px (the touch-target rule) without the
/// extra 48 px tap padding, so they fit the 72 px collapsed sidebar.
final _sidebarIconStyle = IconButton.styleFrom(
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  minimumSize: const Size.square(44),
  fixedSize: const Size.square(44),
);

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.collapsed, this.inDrawer = false});
  final bool collapsed;
  final bool inDrawer;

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
                    child: Text('Digital Assistant', overflow: TextOverflow.clip, softWrap: false, style: DaType.wordmark.copyWith(color: c.textPrimary)),
                  ),
                ),
              if (!inDrawer)
                IconButton(
                  style: _sidebarIconStyle,
                  tooltip: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
                  onPressed: app.toggleSidebar,
                  icon: const Icon(Icons.view_sidebar_outlined, size: 18),
                ),
            ]),
          ),
          const SizedBox(height: DaSpace.s5),
          // Capture meeting: always one click away, on every screen.
          _CaptureButton(collapsed: collapsed, inDrawer: inDrawer),
          // Divider: the button is an action, not a destination.
          Divider(height: DaSpace.s8, thickness: 1, color: c.borderSubtle),
          for (final n in _nav)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _NavItem(
                def: n,
                collapsed: collapsed,
                selected: app.destination == n.destination,
                onTap: () {
                  app.goTo(n.destination);
                  if (inDrawer) Navigator.of(context).pop();
                },
              ),
            ),
          const Spacer(),
          _ProfileMenu(collapsed: collapsed),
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
    final c = DaColors.of(context);
    const icon = Icon(Icons.radio_button_checked_rounded, size: 18);
    // Neutral secondary style (outlined, same colours as the navigation), so
    // it reads as an action that's always there, not as a destination.
    if (collapsed) {
      return Tooltip(
        message: 'Capture meeting',
        waitDuration: const Duration(milliseconds: 300),
        child: Center(
          child: IconButton.outlined(
            style: _sidebarIconStyle.merge(IconButton.styleFrom(
              backgroundColor: c.bgRaised,
              foregroundColor: c.textPrimary,
              side: BorderSide(color: c.borderControl),
            )),
            onPressed: () => _capture(context),
            icon: icon,
          ),
        ),
      );
    }
    return OutlinedButton.icon(onPressed: () => _capture(context), icon: icon, label: const Text('Capture meeting'));
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.def, required this.collapsed, required this.selected, required this.onTap});
  final _NavDef def;
  final bool collapsed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final fg = selected ? c.textPrimary : c.textMuted;
    final item = Material(
      color: selected ? c.bgSunken : Colors.transparent,
      borderRadius: DaRadius.mdAll,
      child: InkWell(
        borderRadius: DaRadius.mdAll,
        hoverColor: c.bgSunken,
        onTap: onTap,
        child: SizedBox(
          height: DaLayout.navItemHeight,
          child: collapsed
              ? Stack(alignment: Alignment.center, children: [
                  Icon(def.icon, size: 18, color: fg),
                  if (def.count != null)
                    Positioned(
                      top: 8,
                      right: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.bgRaised, width: 2)),
                      ),
                    ),
                ])
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DaSpace.s3),
                  child: Row(children: [
                    Icon(def.icon, size: 18, color: fg),
                    const SizedBox(width: DaSpace.s3),
                    Expanded(
                      child: Text(def.label,
                          overflow: TextOverflow.ellipsis,
                          style: DaType.bodyStrong.copyWith(color: fg, fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
                    ),
                    if (def.count != null) DaCount(def.count!),
                  ]),
                ),
        ),
      ),
    );
    final labelled = Semantics(
      selected: selected,
      button: true,
      label: def.count != null ? '${def.label}, ${def.count} new' : def.label,
      excludeSemantics: true,
      child: item,
    );
    return collapsed ? Tooltip(message: def.label, waitDuration: const Duration(milliseconds: 300), child: labelled) : labelled;
  }
}

/// Profile menu: Settings · Golden meeting rules · Help · Appearance · Sign out.
class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.bgRaised),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: DaRadius.mdAll, side: BorderSide(color: c.borderSubtle))),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Row(children: [
            const DaInitials('MK'),
            const SizedBox(width: DaSpace.s3),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mara Köhler', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
              Text('mara@company.com', style: DaType.caption.copyWith(color: c.textMuted)),
            ]),
          ]),
        ),
        const Divider(),
        MenuItemButton(leadingIcon: const Icon(Icons.settings_outlined, size: 18), onPressed: () => app.goTo(Destination.settings), child: const Text('Settings')),
        MenuItemButton(leadingIcon: const Icon(Icons.star_outline_rounded, size: 18), onPressed: () => showGoldenRulesDialog(context), child: const Text('Golden meeting rules')),
        MenuItemButton(leadingIcon: const Icon(Icons.help_outline_rounded, size: 18), onPressed: () => showHelpDialog(context), child: const Text('Help')),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const DaLabel('Appearance'),
            const SizedBox(height: DaSpace.s2),
            const SizedBox(width: 256, child: AppearancePicker(includeSystem: false)),
          ]),
        ),
        const Divider(),
        MenuItemButton(leadingIcon: const Icon(Icons.logout_rounded, size: 18), onPressed: app.signOut, child: const Text('Sign out')),
      ],
      builder: (context, controller, _) {
        void toggle() => controller.isOpen ? controller.close() : controller.open();
        if (collapsed) {
          return Tooltip(
            message: 'Mara Köhler',
            child: Center(child: InkWell(customBorder: const CircleBorder(), onTap: toggle, child: const DaInitials('MK'))),
          );
        }
        return Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: DaRadius.lgAll, side: BorderSide(color: c.borderSubtle)),
          child: InkWell(
            borderRadius: DaRadius.lgAll,
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                const DaInitials('MK'),
                const SizedBox(width: DaSpace.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Mara Köhler', overflow: TextOverflow.ellipsis, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                    Text('Product manager', overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                  ]),
                ),
                Icon(Icons.more_horiz_rounded, size: 18, color: c.textMuted),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// System / Light / Dark. System is the default. Settings shows all three; the
/// profile menu shows only Light / Dark ([includeSystem] false) and then
/// highlights whichever one System currently resolves to.
class AppearancePicker extends StatelessWidget {
  const AppearancePicker({super.key, this.includeSystem = true});
  final bool includeSystem;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    var selected = app.themeMode;
    if (!includeSystem && selected == ThemeMode.system) {
      selected = Theme.of(context).brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
    }
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: [
          if (includeSystem) const ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.desktop_windows_outlined, size: 16), label: Text('System')),
          const ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined, size: 16), label: Text('Light')),
          const ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined, size: 16), label: Text('Dark')),
        ],
        selected: {selected},
        onSelectionChanged: (s) => app.themeMode = s.first,
      ),
    );
  }
}
