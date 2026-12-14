import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/chat_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/other_screens.dart';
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
          home: state.signedIn ? _screenFor(state.destination) : const SignInScreen(),
        ),
      ),
    );
  }

  // Simple state-based navigation for the prototype. Swap for go_router if you
  // need deep links; keep the same six destinations.
  Widget _screenFor(Destination d) => switch (d) {
        Destination.chat => const ChatScreen(),
        Destination.meetings => const MeetingsScreen(),
        Destination.acronyms => const AcronymsScreen(),
        Destination.customization => const CustomizationScreen(),
        Destination.insights => const InsightsScreen(),
        Destination.settings => const SettingsScreen(),
      };
}
