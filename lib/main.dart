import 'package:material_ui/material_ui.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlashCardsApp());
}

class FlashCardsApp extends StatefulWidget {
  const FlashCardsApp({super.key});

  @override
  State<FlashCardsApp> createState() => _FlashCardsAppState();
}

class _FlashCardsAppState extends State<FlashCardsApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlashCards',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: MainShell(
        key: mainShellKey,
        themeMode: _themeMode,
        onThemeModeChanged: (themeMode) {
          setState(() => _themeMode = themeMode);
        },
      ),
    );
  }
}
