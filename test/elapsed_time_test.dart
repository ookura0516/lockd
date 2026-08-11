// LOCKD: THE ROOM — クリアタイム計測と部屋別ベストタイムのテスト。
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockd/data/catalog.dart';
import 'package:lockd/state/game_state.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('addElapsed', () {
    test('累計と部屋内経過の両方に積まれる', () {
      final g = GameState();
      g.addElapsed(30);
      g.addElapsed(15);
      expect(g.elapsedSeconds, 45);
      expect(g.roomElapsedSeconds, 45);
    });

    test('0以下の秒数は無視する', () {
      final g = GameState();
      g.addElapsed(0);
      g.addElapsed(-5);
      expect(g.elapsedSeconds, 0);
    });

    test('クリア後は加算しない（結果画面の滞在時間が乗らない）', () {
      final g = GameState();
      g.finished = true;
      g.addElapsed(10);
      expect(g.elapsedSeconds, 0);
      expect(g.roomElapsedSeconds, 0);
    });
  });

  group('部屋別ベストタイム', () {
    // 出口の錠に必要なカードを直接付与して部屋を突破するヘルパー。
    ActionResult clearCurrentRoom(GameState g) {
      final exit = g.room.hotspots.firstWhere((h) => h.isExit);
      g.discovered.add(exit.requiredCardId!);
      return g.tap(exit);
    }

    test('部屋クリアで所要秒が記録され、部屋内経過は0に戻る', () {
      final g = GameState();
      final roomId = g.room.id;
      g.addElapsed(70);
      final r = clearCurrentRoom(g);
      expect(r.outcome, ActionOutcome.advanced);
      expect(g.bestTimes[roomId], 70);
      expect(g.roomElapsedSeconds, 0);
      expect(g.elapsedSeconds, 70); // 累計は維持される
    });

    test('速いタイムでは更新し、遅いタイムでは上書きしない', () async {
      final g = GameState();
      final roomId = g.room.id;

      g.addElapsed(100);
      clearCurrentRoom(g);
      expect(g.bestTimes[roomId], 100);

      await g.reset();
      g.addElapsed(50);
      clearCurrentRoom(g);
      expect(g.bestTimes[roomId], 50);

      await g.reset();
      g.addElapsed(80);
      clearCurrentRoom(g);
      expect(g.bestTimes[roomId], 50);
    });

    test('最終部屋の脱出でも記録される', () {
      final g = GameState();
      g.roomIndex = kRooms.length - 1;
      final roomId = g.room.id;
      g.addElapsed(42);
      final r = clearCurrentRoom(g);
      expect(r.outcome, ActionOutcome.escaped);
      expect(g.finished, isTrue);
      expect(g.bestTimes[roomId], 42);
    });

    test('reset しても部屋別ベストは残る', () async {
      final g = GameState();
      final roomId = g.room.id;
      g.addElapsed(60);
      clearCurrentRoom(g);
      await g.reset();
      expect(g.bestTimes[roomId], 60);
      expect(g.elapsedSeconds, 0);
      expect(g.roomElapsedSeconds, 0);
    });
  });

  group('永続化', () {
    test('累計・部屋内経過・ベストタイムが保存され復元される', () async {
      final g = GameState();
      final roomId = g.room.id;
      g.addElapsed(90);
      final exit = g.room.hotspots.firstWhere((h) => h.isExit);
      g.discovered.add(exit.requiredCardId!);
      g.tap(exit); // クリア → ベスト記録＋保存
      g.addElapsed(7); // 次の部屋で少し経過
      await pumpEventQueue(); // 非同期の保存を流しきる

      final g2 = GameState();
      await g2.load();
      expect(g2.elapsedSeconds, 97);
      expect(g2.roomElapsedSeconds, 7);
      expect(g2.bestTimes[roomId], 90);
    });

    test('壊れた bestTimes エントリは黙って捨てる', () async {
      SharedPreferences.setMockInitialValues({
        'bestTimes': ['cell:60', 'broken', 'study:oops'],
      });
      final g = GameState();
      await g.load();
      expect(g.bestTimes, {'cell': 60});
    });
  });
}
