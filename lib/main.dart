import 'package:flutter/material.dart';
import 'ookura/boot.dart';
import 'package:ookura_compat/ookura_compat.dart';
import 'package:provider/provider.dart';

import 'screens/title_screen.dart';
import 'state/game_state.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await bootOokura();
  // ookura_core: boots Remote(notices)/Settings/Promo(cross-promo)/Review modules.
  try {
    await OokuraCore.instance.init(appId: 'lockd');
  } catch (e) {
    // ignore init failure; ensure app still launches
  }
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
