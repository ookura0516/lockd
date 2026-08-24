// LOCKD: THE ROOM — メダル評価と真エンディング開放のテスト。
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockd/data/catalog.dart';
import 'package:lockd/state/game_state.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // 出口の錠に必要なカードを直接付与して部屋を突破するヘルパー。
  ActionResult clearCurrentRoom(GameState g) {
    final exit = g.room.hotspots.firstWhere((h) => h.isExit);
    g.discovered.add(exit.requiredCardId!);
    return g.tap(exit);
  }

  group('judgeMedal', () {
    final room = kRooms.first; // cell: parMoves=11, goldTimeSeconds=420

    test('ノーヒント・基準手数・基準タイム以内なら金', () {
      expect(
          GameState.judgeMedal(room,
              seconds: room.goldTimeSeconds,
              moves: room.parMoves + 2,
              hints: 0),
          GameState.medalGold);
    });

    test('ヒントを1つでも見ると金にはならない', () {
      expect(GameState.judgeMedal(room, seconds: 60, moves: 11, hints: 1),
          GameState.medalSilver);
    });

    test('手数・時間が金基準を超えると銀に落ちる', () {
      expect(
          GameState.judgeMedal(room,
              seconds: 60, moves: room.parMoves + 3, hints: 0),
          GameState.medalSilver);
      expect(
          GameState.judgeMedal(room,
              seconds: room.goldTimeSeconds + 1, moves: 11, hints: 0),
          GameState.medalSilver);
    });

    test('銀基準も超えるとクリアでも銅', () {
      expect(GameState.judgeMedal(room, seconds: 60, moves: 11, hints: 3),
          GameState.medalBronze);
      expect(
          GameState.judgeMedal(room,
              seconds: room.goldTimeSeconds * 2 + 1, moves: 11, hints: 0),
          GameState.medalBronze);
    });
  });

  group('メダルの記録', () {
    test('部屋クリアで今回の成績のメダルが残り、部屋内手数は0に戻る', () {
      final g = GameState();
      final roomId = g.room.id;
      g.addElapsed(60);
      clearCurrentRoom(g); // ノーヒント・1手 → 金
      expect(g.bestMedals[roomId], GameState.medalGold);
      expect(g.roomMoves, 0);
    });

    test('後の周回で成績が悪くても最高メダルは下がらない', () async {
      final g = GameState();
      final roomId = g.room.id;
      g.addElapsed(60);
      clearCurrentRoom(g); // 金
      await g.reset();
      g.hintLevel = 3; // ヒントを使い切った周回 → 銅相当
      g.addElapsed(60);
      clearCurrentRoom(g);
      expect(g.bestMedals[roomId], GameState.medalGold);
    });

    test('reset しても bestMedals は残る', () async {
      final g = GameState();
      final roomId = g.room.id;
      clearCurrentRoom(g);
      await g.reset();
      expect(g.bestMedals[roomId], isNotNull);
    });
  });

  group('真エンディング', () {
    test('全部屋金で開放され、隠しカードが図鑑に加わる', () {
      final g = GameState();
      for (final r in kRooms.skip(1)) {
        g.bestMedals[r.id] = GameState.medalGold;
      }
      expect(g.trueEnded, isFalse);
      g.addElapsed(60);
      clearCurrentRoom(g); // 最初の部屋を金でクリア → 全部屋金
      expect(g.trueEnded, isTrue);
      expect(g.lifetimeDiscovered.contains(kTrueEndCardId), isTrue);
    });

    test('銀が混ざっているあいだは開放されない', () {
      final g = GameState();
      for (final r in kRooms) {
        g.bestMedals[r.id] = GameState.medalGold;
      }
      g.bestMedals[kRooms.last.id] = GameState.medalSilver;
      expect(g.trueEnded, isFalse);
    });
  });

  group('永続化と後方互換', () {
    test('メダル・部屋内手数・ヒント開示数が保存され復元される', () async {
      final g = GameState();
      final roomId = g.room.id;
      clearCurrentRoom(g); // 金メダルを記録して保存
      g.nextHint(); // 次の部屋でヒントを1つ開示
      g.tap(g.room.hotspots.first); // 部屋内手数を1つ積む
      await pumpEventQueue();

      final g2 = GameState();
      await g2.load();
      expect(g2.bestMedals[roomId], GameState.medalGold);
      expect(g2.hintLevel, 1);
      expect(g2.roomMoves, 1);
    });

    test('新キーの無い旧セーブは既定値で読める', () async {
      // v2.7.0 以前のセーブにはメダル系のキーが存在しない。
      SharedPreferences.setMockInitialValues({
        'roomIndex': 2,
        'moves': 25,
        'elapsed': 300,
        'roomElapsed': 40,
        'bestTimes': ['cell:100', 'study:120'],
        'finished': false,
      });
      final g = GameState();
      await g.load();
      expect(g.bestMedals, isEmpty);
      expect(g.roomMoves, 0);
      expect(g.hintLevel, 0);
      expect(g.trueEnded, isFalse);
      expect(g.bestTimes['cell'], 100); // 既存の記録は壊れない
    });

    test('壊れた bestMedals エントリは黙って捨てる', () async {
      SharedPreferences.setMockInitialValues({
        'bestMedals': ['cell:3', 'broken', 'study:oops'],
      });
      final g = GameState();
      await g.load();
      expect(g.bestMedals, {'cell': 3});
    });
  });
}
