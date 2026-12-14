import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/acronyms_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/other_screens.dart';
import 'screens/search_screen.dart';
import 'theme/da_forui_theme.dart';
import 'theme/da_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  runApp(DigitalAssistantApp(state: state));
}

class DigitalAssistantApp extends StatelessWidget {
  const DigitalAssistantApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Digital Assistant',
          debugShowCheckedModeBanner: false,
          theme: DaTheme.light(),
          darkTheme: DaTheme.dark(),
          themeMode: state.themeMode, // System (default) / Light / Dark
          localizationsDelegates: FLocalizations.localizationsDelegates,
          // The UI copy is English only, so Forui's own strings (e.g. "Password",
          // "Show password") stay English too, whatever the device language.
          supportedLocales: const [Locale('en')],
          // Forui widgets read FTheme, built from the same tokens as the
          // Material theme above. FToaster hosts toasts, FTooltipGroup lets
          // neighbouring tooltips open instantly after the first one.
          builder: (context, child) => DaForuiScope(
            child: FToaster(child: FTooltipGroup(child: child!)),
          ),
          home: state.signedIn ? _screenFor(state.destination) : const SignInScreen(),
        ),
      ),
    );
  }

  // Simple state-based navigation for the prototype. Swap for go_router if you
  // need deep links; keep the same seven destinations.
  Widget _screenFor(Destination d) => switch (d) {
        Destination.chat => const ChatScreen(),
        Destination.meetings => const MeetingsScreen(),
        Destination.search => const SearchScreen(),
        Destination.acronyms => const AcronymsScreen(),
        Destination.customization => const CustomizationScreen(),
        Destination.insights => const InsightsScreen(),
        Destination.settings => const SettingsScreen(),
      };
}
