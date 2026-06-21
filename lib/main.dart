import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/title_screen.dart';
import 'state/game_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameState()..load(),
      child: const LockdApp(),
    ),
  );
}

class LockdApp extends StatelessWidget {
  const LockdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LOCKD: THE ROOM',
      debugShowCheckedModeBanner: false,
      theme: LockdTheme.dark,
      home: const TitleScreen(),
    );
  }
}
