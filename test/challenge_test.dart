// LOCKD: THE ROOM — 部屋セレクト＆メダル再挑戦（チャレンジ）のテスト。
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockd/data/catalog.dart';
import 'package:lockd/state/game_state.dart';

/// Intended solve route for each room played standalone (challenge mode).
/// Steps: ['tap', hotspotId] or ['mix', cardA, cardB].
/// Each route matches the room's parMoves exactly.
const Map<String, List<List<String>>> kIntendedRoutes = {
  'cell': [
    ['tap', 'bed'],
    ['tap', 'corner'],
    ['tap', 'hook'],
    ['tap', 'crack'],
    ['mix', 'wire', 'stick'],
    ['tap', 'cabinet'],
    ['mix', 'rag', 'oil'],
    ['mix', 'oilyrag', 'stick'],
    ['mix', 'torch_unlit', 'flint'],
    ['tap', 'vent'],
    ['tap', 'door1'],
  ],
  'study': [
    ['tap', 'desk'],
    ['tap', 'drawer'],
    ['tap', 'bluebook'],
    ['tap', 'redbook'],
    ['mix', 'string', 'magnet'],
    ['tap', 'grate'],
    ['tap', 'safe'],
    ['mix', 'bluebook', 'redbook'],
    ['tap', 'safedial'],
    ['tap', 'door2'],
  ],
  'tower': [
    ['tap', 'floor3'],
    ['tap', 'window_broken'],
    ['tap', 'coil'],
    ['tap', 'decor'],
    ['tap', 'shelf3'],
    ['mix', 'gear', 'handle'],
    ['tap', 'clock'],
    ['tap', 'crankslot'],
    ['mix', 'rope', 'hook'],
    ['tap', 'hatch'],
  ],
  'cistern': [
    ['tap', 'rubble'],
    ['tap', 'nook'],
    ['tap', 'waterbed'],
    ['mix', 'valvewheel', 'pipe'],
    ['tap', 'valve'],
    ['tap', 'mud'],
    ['mix', 'rustykey', 'oilcan'],
    ['tap', 'lowdoor'],
  ],
  'glasshouse': [
    ['tap', 'bench'],
    ['tap', 'shelf5'],
    ['tap', 'sacks'],
    ['tap', 'barrel'],
    ['mix', 'seed', 'fertilizer'],
    ['mix', 'seedbed', 'fullcan'],
    ['tap', 'case'],
    ['tap', 'trellis'],
    ['tap', 'skylight'],
  ],
};

/// Walk a room's intended route, asserting that every step lands.
ActionResult walkRoute(GameState g, String roomId) {
  late ActionResult r;
  for (final step in kIntendedRoutes[roomId]!) {
    if (step[0] == 'tap') {
      final h = g.room.hotspot(step[1]);
      expect(h, isNotNull, reason: '$roomId: hotspot ${step[1]} が無い');
      r = g.tap(h!);
      expect(r.outcome, isNot(ActionOutcome.nothing),
          reason: '$roomId: ${step[1]} で詰まった（${r.message}）');
    } else {
      r = g.combine(step[1], step[2]);
      expect(r.outcome, ActionOutcome.gained,
          reason: '$roomId: ${step[1]}+${step[2]} の合成に失敗');
    }
  }
  return r;
}

/// Snapshot every SharedPreferences key/value pair.
Future<Map<String, Object?>> snapshotPrefs() async {
  final p = await SharedPreferences.getInstance();
  return {for (final k in p.getKeys()) k: p.get(k)};
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('チャレンジの前提カード', () {
    test('全部屋分の前提カード定義が存在し、実在カードのみを含む', () {
      final ids = kCards.map((c) => c.id).toSet();
      for (final room in kRooms) {
        final prereqs = kChallengePrereqCards[room.id];
        expect(prereqs, isNotNull, reason: '${room.id} の前提カード定義が無い');
        for (final id in prereqs!) {
          expect(ids.contains(id), isTrue, reason: '$id 未定義');
        }
      }
    });

    test('チャレンジ開始時に対象部屋の前提カードが付与される', () {
      final cistern = GameState.challenge(3);
      expect(cistern.room.id, 'cistern');
      expect(cistern.discovered, containsAll(['magnetline', 'oilcan']));
      final glasshouse = GameState.challenge(4);
      expect(glasshouse.discovered, contains('lockpick'));
      expect(GameState.challenge(0).discovered, isEmpty);
    });
  });

  group('チャレンジのソルバビリティ（全部屋・意図ルート）', () {
    for (var i = 0; i < kRooms.length; i++) {
      final room = kRooms[i];
      test('${room.id} が前提カードだけから意図ルートで解ける', () {
        int? seconds;
        int? moves;
        int? hints;
        final g = GameState.challenge(i, onChallengeCleared: (s, m, h) {
          seconds = s;
          moves = m;
          hints = h;
        });
        g.addElapsed(30);
        final last = walkRoute(g, room.id);
        expect(last.outcome, ActionOutcome.escaped,
            reason: '${room.id} の出口で脱出できない');
        expect(g.finished, isTrue);
        // The clear result is handed over exactly once with this run's stats.
        expect(seconds, 30);
        expect(moves, kIntendedRoutes[room.id]!.length);
        expect(hints, 0);
        // The intended route matches the room's par (gold is reachable).
        expect(moves, room.parMoves,
            reason: '${room.id} の意図ルート手数が parMoves とズレている');
      });
    }
  });

  group('チャレンジ中の本編セーブ保護', () {
    // Realistic mid-game save: main run currently inside the cistern.
    // lifetimeDiscovered is a superset of discovered, as load() enforces.
    void seedMainSave() {
      SharedPreferences.setMockInitialValues({
        'roomIndex': 3,
        'discovered': ['magnetline', 'oilcan', 'lockpick', 'pipe'],
        'resolved': [
          'cell/door1', 'study/door2', 'tower/hatch', 'cistern/rubble',
        ],
        'revealed': ['study/safedial'],
        'moves': 40,
        'roomMoves': 1,
        'hintLevel': 1,
        'elapsed': 900,
        'roomElapsed': 60,
        'bestTimes': ['cell:100', 'study:200', 'tower:300'],
        'bestMedals': ['cell:3', 'study:2', 'tower:1'],
        'finished': false,
        'lifetimeDiscovered': [
          'wire', 'stick', 'lockpick', 'magnetline', 'oilcan', 'pipe',
        ],
        // Record key like the two above: written by _saveRecords(), so a
        // seeded save has to carry it or the key-set comparison drifts.
        'discoveredRecipes': <String>[],
      });
    }

    test('チャレンジ状態の操作は何も保存しない', () async {
      final g = GameState.challenge(0);
      g.tap(g.room.hotspot('bed')!);
      g.tap(g.room.hotspot('corner')!);
      g.combine('wire', 'stick');
      g.nextHint();
      g.addElapsed(10);
      await pumpEventQueue();
      final p = await SharedPreferences.getInstance();
      expect(p.getKeys(), isEmpty);
    });

    test('チャレンジ状態で結果を記録しようとしても、1キーも書かない', () async {
      seedMainSave();
      final before = await snapshotPrefs();
      final g = GameState.challenge(0);
      // Recording belongs to the main run. Wiring a challenge state to its
      // own result is a bug: it trips the assert, and even with asserts off
      // the save guard keeps every key untouched.
      await expectLater(
        g.applyChallengeResult(kRooms[0],
            seconds: 10, moves: kRooms[0].parMoves, hints: 0),
        throwsA(isA<AssertionError>()),
      );
      await pumpEventQueue();
      expect(await snapshotPrefs(), before);
      expect(g.bestTimes, isEmpty);
      expect(g.bestMedals, isEmpty);
    });

    test('途中離脱ならセーブは1キーも変わらない', () async {
      seedMainSave();
      final before = await snapshotPrefs();
      final main = GameState();
      await main.load();
      // Play half a challenge, then abandon (no clear callback fires).
      final g = GameState.challenge(0, onChallengeCleared: (s, m, h) {
        main.applyChallengeResult(kRooms[0], seconds: s, moves: m, hints: h);
      });
      g.tap(g.room.hotspot('bed')!);
      g.tap(g.room.hotspot('corner')!);
      g.combine('wire', 'stick');
      g.nextHint();
      g.addElapsed(45);
      await pumpEventQueue();
      expect(await snapshotPrefs(), before);
    });

    test('既存ベストに届かないクリアでも全キー不変', () async {
      seedMainSave();
      final before = await snapshotPrefs();
      final main = GameState();
      await main.load();
      final g = GameState.challenge(0, onChallengeCleared: (s, m, h) {
        main.applyChallengeResult(kRooms[0], seconds: s, moves: m, hints: h);
      });
      // Bronze-grade run: 3 hints and a time far beyond the stored best.
      g.nextHint();
      g.nextHint();
      g.nextHint();
      g.addElapsed(2000);
      final last = walkRoute(g, 'cell');
      expect(last.outcome, ActionOutcome.escaped);
      await pumpEventQueue();
      expect(await snapshotPrefs(), before);
    });

    test('ベスト更新時も進行キーは不変で、記録キーだけ更新される', () async {
      seedMainSave();
      final before = await snapshotPrefs();
      final main = GameState();
      await main.load();
      final g = GameState.challenge(2, onChallengeCleared: (s, m, h) {
        main.applyChallengeResult(kRooms[2], seconds: s, moves: m, hints: h);
      });
      g.addElapsed(30); // gold-grade run for the tower
      final last = walkRoute(g, 'tower');
      expect(last.outcome, ActionOutcome.escaped);
      await pumpEventQueue();

      final after = await snapshotPrefs();
      expect(after.keys.toSet(), before.keys.toSet());
      for (final k in before.keys) {
        if (k == 'bestTimes' || k == 'bestMedals') continue;
        expect(after[k], before[k], reason: '本編キー $k が変わった');
      }
      expect(after['bestTimes'], ['cell:100', 'study:200', 'tower:30']);
      expect(after['bestMedals'], ['cell:3', 'study:2', 'tower:3']);

      // The main run's in-memory progression is untouched too.
      expect(main.roomIndex, 3);
      expect(main.moves, 40);
      expect(main.roomMoves, 1);
      expect(main.hintLevel, 1);
      expect(main.elapsedSeconds, 900);
      expect(main.roomElapsedSeconds, 60);
      expect(main.finished, isFalse);
      expect(main.discovered, {'magnetline', 'oilcan', 'lockpick', 'pipe'});
    });
  });

  group('チャレンジ結果の記録', () {
    test('良い成績はベストを更新し、悪い成績は上書きしない', () async {
      final main = GameState();
      main.bestTimes['cell'] = 100;
      main.bestMedals['cell'] = GameState.medalSilver;
      await main.applyChallengeResult(kRooms[0],
          seconds: 50, moves: kRooms[0].parMoves, hints: 0); // gold
      expect(main.bestTimes['cell'], 50);
      expect(main.bestMedals['cell'], GameState.medalGold);
      await main.applyChallengeResult(kRooms[0],
          seconds: 999, moves: 99, hints: 3); // bronze, slower
      expect(main.bestTimes['cell'], 50);
      expect(main.bestMedals['cell'], GameState.medalGold);
    });

    test('チャレンジで最後の金が揃うと真エンディングが開放される', () async {
      final main = GameState();
      for (final r in kRooms.take(kRooms.length - 1)) {
        main.bestMedals[r.id] = GameState.medalGold;
      }
      expect(main.trueEnded, isFalse);
      await main.applyChallengeResult(kRooms.last,
          seconds: 10, moves: kRooms.last.parMoves, hints: 0);
      expect(main.trueEnded, isTrue);
      expect(main.lifetimeDiscovered.contains(kTrueEndCardId), isTrue);
    });
  });
}
