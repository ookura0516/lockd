// ストア用スクリーンショットを自動撮影する integration test。
// flutter drive で実行し、各画面を store/screens/*.png に保存する。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockd/screens/title_screen.dart';
import 'package:lockd/screens/room_screen.dart';
import 'package:lockd/screens/combine_screen.dart';
import 'package:lockd/screens/victory_screen.dart';
import 'package:lockd/state/game_state.dart';
import 'package:lockd/theme.dart';

Widget _wrap(GameState game, Widget home) {
  return ChangeNotifierProvider<GameState>.value(
    value: game,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: LockdTheme.dark,
      home: home,
    ),
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('capture store screenshots', (tester) async {
    await binding.convertFlutterSurfaceToImage();

    // 1) タイトル
    final titleGame = GameState();
    await titleGame.load(); // loaded=true にしてスピナーを止める
    await tester.pumpWidget(_wrap(titleGame, const TitleScreen()));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('01_title');

    // 2) 部屋（Act 1：いくつか調べ終えた状態）
    final roomGame = GameState();
    roomGame.discovered.addAll(['wire', 'stick', 'rag', 'flint']);
    roomGame.resolved.addAll(
        ['cell/bed', 'cell/corner', 'cell/hook', 'cell/crack']);
    await tester.pumpWidget(_wrap(roomGame, const RoomScreen()));
    await tester.pumpAndSettle();
    // 部屋イントロのダイアログを閉じる
    final introBtn = find.text('調べはじめる');
    if (introBtn.evaluate().isNotEmpty) {
      await tester.tap(introBtn);
      await tester.pumpAndSettle();
    }
    await binding.takeScreenshot('02_room');

    // 3) 合成画面（針金 ＋ 木の棒 を選択した瞬間）
    final combineGame = GameState();
    combineGame.discovered
        .addAll(['wire', 'stick', 'rag', 'flint', 'oil', 'lockpick']);
    await tester.pumpWidget(_wrap(combineGame, const CombineScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('針金').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('木の棒').first);
    await tester.pumpAndSettle();
    await binding.takeScreenshot('03_combine');

    // 4) 合成成功ダイアログ
    await tester.tap(find.text('合成する'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('04_craft');
    // ダイアログを閉じる
    final recv = find.text('受け取る');
    if (recv.evaluate().isNotEmpty) {
      await tester.tap(recv);
      await tester.pumpAndSettle();
    }

    // 5) 脱出成功
    final winGame = GameState();
    winGame.finished = true;
    winGame.moves = 38;
    winGame.discovered.addAll([
      'wire', 'stick', 'rag', 'flint', 'lockpick', 'oil', 'oilyrag',
      'torch_unlit', 'torch', 'key1', 'string', 'magnet', 'magnetline',
      'safekey', 'bluebook', 'redbook', 'code', 'key2', 'gear', 'handle',
      'crank', 'rope', 'hook', 'grapnel', 'oilcan',
    ]);
    await tester.pumpWidget(_wrap(winGame, const VictoryScreen()));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05_victory');
  });
}
