// LOCKD: THE ROOM — ロジック / コンテンツ整合性テスト。
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockd/data/catalog.dart';
import 'package:lockd/state/game_state.dart';

void main() {
  group('カタログ整合性', () {
    test('カードidは一意', () {
      final ids = kCards.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('レシピの入力・出力は実在するカード', () {
      final ids = kCards.map((c) => c.id).toSet();
      for (final r in kRecipes) {
        expect(ids.contains(r.inputA), isTrue, reason: '${r.inputA} 未定義');
        expect(ids.contains(r.inputB), isTrue, reason: '${r.inputB} 未定義');
        expect(ids.contains(r.output), isTrue, reason: '${r.output} 未定義');
      }
    });

    test('合成結果カードには crafted フラグ', () {
      for (final r in kRecipes) {
        expect(cardById(r.output).crafted, isTrue,
            reason: '${r.output} は crafted であるべき');
      }
    });

    test('ホットスポットの参照カードは実在し、reveal先も存在する', () {
      final ids = kCards.map((c) => c.id).toSet();
      for (final room in kRooms) {
        final hotIds = room.hotspots.map((h) => h.id).toSet();
        for (final h in room.hotspots) {
          if (h.requiredCardId != null) {
            expect(ids.contains(h.requiredCardId), isTrue);
          }
          if (h.gainCardId != null) {
            expect(ids.contains(h.gainCardId), isTrue);
          }
          for (final rid in h.revealIds) {
            expect(hotIds.contains(rid), isTrue,
                reason: '$rid は ${room.id} に存在しない');
          }
        }
      }
    });

    test('各部屋にちょうど1つの出口がある', () {
      for (final room in kRooms) {
        final exits = room.hotspots.where((h) => h.isExit).length;
        expect(exits, 1, reason: '${room.id} の出口数');
      }
    });
  });

  group('合成ロジック', () {
    test('順不同でレシピが成立する', () {
      expect(findRecipe('wire', 'stick')?.output, 'lockpick');
      expect(findRecipe('stick', 'wire')?.output, 'lockpick');
    });

    test('存在しない組み合わせは null', () {
      expect(findRecipe('wire', 'flint'), isNull);
    });
  });

  group('GameState 進行', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('調べるとカードを入手し解決済みになる', () {
      final g = GameState();
      final r = g.tap(g.room.hotspot('bed')!);
      expect(r.outcome, ActionOutcome.gained);
      expect(g.has('wire'), isTrue);
      expect(g.isResolved('bed'), isTrue);
    });

    test('必要カードが無い錠は開かない', () {
      final g = GameState();
      final r = g.tap(g.room.hotspot('cabinet')!);
      expect(r.outcome, ActionOutcome.nothing);
      expect(g.isResolved('cabinet'), isFalse);
    });

    test('合成で道具を作り、錠を開けられる', () {
      final g = GameState();
      g.tap(g.room.hotspot('bed')!);
      g.tap(g.room.hotspot('corner')!);
      final c = g.combine('wire', 'stick');
      expect(c.outcome, ActionOutcome.gained);
      expect(g.has('lockpick'), isTrue);
      final cab = g.tap(g.room.hotspot('cabinet')!);
      expect(cab.outcome, ActionOutcome.unlocked);
      expect(g.has('oil'), isTrue);
    });

    test('間違ったカードを錠に使うと効果がない', () {
      final g = GameState();
      g.tap(g.room.hotspot('bed')!);
      final r = g.useCardOn(g.room.hotspot('cabinet')!, 'wire');
      expect(r.outcome, ActionOutcome.nothing);
      expect(g.isResolved('cabinet'), isFalse);
    });

    test('隠しホットスポットは解錠で出現する', () {
      final g = GameState();
      g.roomIndex = 1; // study
      expect(g.visibleHotspots.any((h) => h.id == 'safedial'), isFalse);
      g.discovered.add('safekey');
      g.tap(g.room.hotspot('safe')!);
      expect(g.visibleHotspots.any((h) => h.id == 'safedial'), isTrue);
    });
  });

  group('全部屋クリア（ソルバビリティ）', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('意図したルートで最後まで脱出できる', () {
      final g = GameState();

      // Room 1
      for (final id in ['bed', 'corner', 'hook', 'crack']) {
        g.tap(g.room.hotspot(id)!);
      }
      g.combine('wire', 'stick');
      g.tap(g.room.hotspot('cabinet')!);
      g.combine('rag', 'oil');
      g.combine('oilyrag', 'stick');
      g.combine('torch_unlit', 'flint');
      g.tap(g.room.hotspot('vent')!);
      final exit1 = g.tap(g.room.hotspot('door1')!);
      expect(exit1.outcome, ActionOutcome.advanced);
      expect(g.roomIndex, 1);

      // Room 2
      for (final id in ['desk', 'drawer', 'bluebook', 'redbook']) {
        g.tap(g.room.hotspot(id)!);
      }
      g.combine('string', 'magnet');
      g.tap(g.room.hotspot('grate')!);
      g.tap(g.room.hotspot('safe')!);
      g.combine('bluebook', 'redbook');
      g.tap(g.room.hotspot('safedial')!);
      final exit2 = g.tap(g.room.hotspot('door2')!);
      expect(exit2.outcome, ActionOutcome.advanced);
      expect(g.roomIndex, 2);

      // Room 3
      for (final id in ['floor3', 'window_broken', 'coil', 'decor', 'shelf3']) {
        g.tap(g.room.hotspot(id)!);
      }
      g.combine('gear', 'handle');
      g.tap(g.room.hotspot('clock')!);
      g.tap(g.room.hotspot('crankslot')!);
      g.combine('rope', 'hook');
      final exit3 = g.tap(g.room.hotspot('hatch')!);
      expect(exit3.outcome, ActionOutcome.advanced);
      expect(g.roomIndex, 3);

      // Room 4（持ち越した磁石の釣り具と油差しを再利用する）
      for (final id in ['rubble', 'nook']) {
        g.tap(g.room.hotspot(id)!);
      }
      g.tap(g.room.hotspot('waterbed')!);
      g.combine('valvewheel', 'pipe');
      g.tap(g.room.hotspot('valve')!);
      expect(g.visibleHotspots.any((h) => h.id == 'mud'), isTrue);
      g.tap(g.room.hotspot('mud')!);
      g.combine('rustykey', 'oilcan');
      final exit4 = g.tap(g.room.hotspot('lowdoor')!);
      expect(exit4.outcome, ActionOutcome.advanced);
      expect(g.roomIndex, 4);

      // Room 5
      for (final id in ['bench', 'shelf5', 'sacks']) {
        g.tap(g.room.hotspot(id)!);
      }
      g.tap(g.room.hotspot('barrel')!);
      g.combine('seed', 'fertilizer');
      g.combine('seedbed', 'fullcan');
      g.tap(g.room.hotspot('case')!); // 独房で作った開錠ピックを再利用
      expect(g.has('skykey'), isTrue);
      g.tap(g.room.hotspot('trellis')!);
      expect(g.visibleHotspots.any((h) => h.id == 'skylight'), isTrue);
      final exit5 = g.tap(g.room.hotspot('skylight')!);
      expect(exit5.outcome, ActionOutcome.escaped);
      expect(g.finished, isTrue);
    });

    test('仕掛けが要求するカードは、その部屋までに必ず手が届く', () {
      // 部屋をまたいで持ち越す前提の仕掛け（水底=磁石の釣り具、
      // 陳列箱=開錠ピック、錆びた鍵=油差し）が破綻していないかを見る。
      final available = <String>{};

      void expand() {
        bool changed = true;
        while (changed) {
          changed = false;
          for (final r in kRecipes) {
            if (available.contains(r.inputA) &&
                available.contains(r.inputB) &&
                available.add(r.output)) {
              changed = true;
            }
          }
        }
      }

      for (final room in kRooms) {
        for (final h in room.hotspots) {
          if (h.gainCardId != null) available.add(h.gainCardId!);
        }
        expand();
        for (final h in room.hotspots) {
          final need = h.requiredCardId;
          if (need == null) continue;
          expect(available.contains(need), isTrue,
              reason: '${room.id}/${h.id} が要求する $need の入手経路がない');
        }
      }
    });
  });

  group('合成ラボ', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('素材だけから全レシピに到達できる', () {
      // ラボは素材（crafted でないカード）しか卓に出さないので、
      // そこから閉包を取って全レシピの入力が揃うことを確かめる。
      // ここが崩れると、卓上で永遠に作れないレシピが生まれる。
      final have = {for (final c in labMaterials()) c.id};
      var grew = true;
      while (grew) {
        grew = false;
        for (final r in kRecipes) {
          if (have.contains(r.output)) continue;
          if (have.contains(r.inputA) && have.contains(r.inputB)) {
            have.add(r.output);
            grew = true;
          }
        }
      }
      for (final r in kRecipes) {
        expect(have.contains(r.inputA), isTrue, reason: '${r.inputA} に到達不能');
        expect(have.contains(r.inputB), isTrue, reason: '${r.inputB} に到達不能');
      }
    });

    test('カタログから消えたレシピは進捗に数えない', () async {
      final g = GameState();
      await g.load();
      // 端末に残った古いキー（実在しないレシピ）を1つ混ぜる。
      g.discoveredRecipes.add(recipeKey('nosuch', 'card'));
      expect(g.labFoundCount, 0);
      g.labCombine('wire', 'stick');
      expect(g.labFoundCount, 1);
      expect(g.labFoundCount, lessThanOrEqualTo(kRecipes.length));
    });

    test('recipeKey は順不同', () {
      expect(recipeKey('wire', 'stick'), recipeKey('stick', 'wire'));
    });

    test('ラボは開放前は閉じている', () async {
      final g = GameState();
      await g.load();
      expect(g.labUnlocked, isFalse);
      for (final r in kRooms) {
        g.bestMedals[r.id] = GameState.medalBronze;
      }
      expect(g.labUnlocked, isTrue);
    });

    test('labCombine は本編の進行を書き換えない', () async {
      final g = GameState();
      await g.load();
      final beforeDeck = g.discovered.toSet();
      final beforeMoves = g.moves;
      final beforeRoom = g.roomIndex;

      final r = g.labCombine('wire', 'stick'); // lockpick
      expect(r.outcome, ActionOutcome.gained);
      expect(g.discoveredRecipes.contains(recipeKey('wire', 'stick')), isTrue);
      expect(g.lifetimeDiscovered.contains('lockpick'), isTrue);

      // 進行側は完全に据え置き。
      expect(g.discovered, beforeDeck);
      expect(g.moves, beforeMoves);
      expect(g.roomIndex, beforeRoom);

      // 2回目は「発見済み」で、新規扱いにはならない。
      expect(g.labCombine('stick', 'wire').outcome, ActionOutcome.alreadyHave);
    });

    test('labDeck は発見したぶんだけ増える', () async {
      final g = GameState();
      await g.load();
      final base = g.labDeck.length;
      expect(g.labDeck.any((c) => c.id == 'lockpick'), isFalse);
      g.labCombine('wire', 'stick');
      expect(g.labDeck.length, base + 1);
      expect(g.labDeck.any((c) => c.id == 'lockpick'), isTrue);
    });

    test('seedLabRecipes は本編で作った合成を引き継ぐ', () async {
      final g = GameState();
      await g.load();
      g.lifetimeDiscovered.add('lockpick');
      await g.seedLabRecipes();
      expect(g.discoveredRecipes.contains(recipeKey('wire', 'stick')), isTrue);
    });

    test('発見済みレシピは保存されて読み直せる', () async {
      final g = GameState();
      await g.load();
      g.labCombine('wire', 'magnet'); // compass（隠しレシピ）
      await Future<void>.delayed(Duration.zero);

      final g2 = GameState();
      await g2.load();
      expect(g2.discoveredRecipes.contains(recipeKey('wire', 'magnet')), isTrue);
      expect(g2.lifetimeDiscovered.contains('compass'), isTrue);
    });
  });
}
