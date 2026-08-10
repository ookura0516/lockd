import 'package:flutter/material.dart';
import 'package:ookura_boot/ookura_boot.dart';
import 'gen/ookura_boot_config.g.dart';
import 'ookura/boot.dart';
import 'package:ookura_compat/ookura_compat.dart';
import 'package:provider/provider.dart';

import 'screens/title_screen.dart';
import 'state/game_state.dart';
import 'theme.dart';

void main() {
  // 安全起動。runApp が最初に走り、初期化は下の BootTask で追いかける。
  // 例外は runZonedGuarded / PlatformDispatcher.onError / ErrorWidget.builder
  // の3経路で拾われ、白画面にはならない。
  ookuraGuardedMain(
    config: kOokuraBootConfig,
    appBuilder: (boot) => ChangeNotifierProvider(
      create: (_) => GameState()..load(),
      child: const LockdApp(),
    ),
    tasks: () => [
      // 旧 main() の初期化。タイムアウト付きで、失敗しても起動は続く。
      BootTask('legacy-init', () async {
          await bootOokura();
          // ookura_core: boots Remote(notices)/Settings/Promo(cross-promo)/Review modules.
          try {
            await OokuraCore.instance.init(appId: 'lockd');
          } catch (e) {
            // ignore init failure; ensure app still launches
          }
      }, timeout: const Duration(seconds: 12)),
    ],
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
