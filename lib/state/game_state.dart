import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog.dart';
import '../models.dart';

/// 仕掛けにカードを使った/合成を試みた結果。UI 側で演出に使う。
enum ActionOutcome { gained, unlocked, advanced, escaped, nothing, alreadyHave }

class ActionResult {
  final ActionOutcome outcome;
  final String message;
  final GameCard? card;
  const ActionResult(this.outcome, this.message, {this.card});
}

class GameState extends ChangeNotifier {
  GameState()
      : isChallenge = false,
        onChallengeCleared = null;

  /// Throwaway state for re-challenging a single cleared room.
  /// Starts in the target room with its prerequisite cards
  /// ([kChallengePrereqCards]) granted, and [_save] never writes to the
  /// main save keys. The clear result is handed to the main-run state
  /// through [onChallengeCleared].
  GameState.challenge(int targetRoomIndex, {this.onChallengeCleared})
      : isChallenge = true {
    roomIndex = targetRoomIndex.clamp(0, kRooms.length - 1);
    discovered.addAll(kChallengePrereqCards[room.id] ?? const []);
    _loaded = true;
  }

  /// Whether this instance is a single-room challenge session.
  final bool isChallenge;

  /// Called the moment a challenge exit is solved, with the run's
  /// seconds / moves / hints so the main state can record the best.
  final void Function(int seconds, int moves, int hints)? onChallengeCleared;

  // 進行状況
  int roomIndex = 0;
  final Set<String> discovered = {}; // 所持カード id
  final Set<String> resolved = {}; // 解決済みホットスポット id（部屋接頭辞付き）
  final Set<String> revealed = {}; // 出現させた隠しホットスポット id（部屋接頭辞付き）
  int moves = 0;
  int roomMoves = 0; // 現在の部屋に入ってからの操作数（メダル判定用）
  int hintLevel = 0; // 現在の部屋で開示したヒント数
  bool finished = false; // 全部屋クリア
  int elapsedSeconds = 0; // クリアまでの累計秒（簡易計測）
  int roomElapsedSeconds = 0; // 現在の部屋に入ってからの秒数
  final Map<String, int> bestTimes = {}; // 部屋id → ベスト秒（リセット後も残す）
  /// 部屋id → これまでの最高メダル（3=金 2=銀 1=銅。リセット後も残す）。
  final Map<String, int> bestMedals = {};
  /// これまでに一度でも入手・合成したカード（図鑑用。リセット後も残す）。
  final Set<String> lifetimeDiscovered = {};

  /// これまでに一度でも成立させた合成の [recipeKey]（合成ラボの進捗。
  /// 挑戦をまたぐ記録なのでリセットでは消さない）。
  final Set<String> discoveredRecipes = {};
  bool _loaded = false;

  bool get loaded => _loaded;
  GameRoom get room => kRooms[roomIndex.clamp(0, kRooms.length - 1)];
  bool get hasSave => discovered.isNotEmpty || resolved.isNotEmpty || roomIndex > 0;

  // ---- メダル評価 ----

  static const int medalGold = 3;
  static const int medalSilver = 2;
  static const int medalBronze = 1;

  /// 1回の部屋クリア成績からメダルを判定する（3=金 2=銀 1=銅）。
  /// 金＝ノーヒント・基準手数+2以内・基準タイム以内。
  /// 銀＝ヒント2つ以内・基準手数+8以内・基準タイムの2倍以内。銅＝クリア。
  static int judgeMedal(GameRoom room,
      {required int seconds, required int moves, required int hints}) {
    if (hints == 0 &&
        moves <= room.parMoves + 2 &&
        seconds <= room.goldTimeSeconds) {
      return medalGold;
    }
    if (hints <= 2 &&
        moves <= room.parMoves + 8 &&
        seconds <= room.goldTimeSeconds * 2) {
      return medalSilver;
    }
    return medalBronze;
  }

  /// メダルランクの表示用絵文字（0=未獲得）。
  static String medalEmoji(int rank) => switch (rank) {
        medalGold => '🥇',
        medalSilver => '🥈',
        medalBronze => '🥉',
        _ => '—',
      };

  /// その部屋のこれまでの最高メダル（0=未クリア）。
  int medalRank(String roomId) => bestMedals[roomId] ?? 0;

  /// 全部屋で金メダル＝真エンディング（隠しカード＋追加エピローグ）開放。
  bool get trueEnded =>
      kRooms.every((r) => (bestMedals[r.id] ?? 0) >= medalGold);

  // ---- 合成ラボ ----

  /// 合成ラボの開放条件＝全部屋に一度でもメダルが付いている（＝一周した）。
  /// [finished] ではなく [bestMedals] を見るのは、はじめからやり直しても
  /// 記録は消えない＝一度脱出した人からラボを取り上げないため。
  bool get labUnlocked =>
      kRooms.isNotEmpty && kRooms.every((r) => (bestMedals[r.id] ?? 0) > 0);

  /// 現在のカタログに実在する発見済みレシピの数。
  ///
  /// [discoveredRecipes] は端末に残り続けるので、カタログからレシピを
  /// 削った版では古いキーが残る。そのまま数えると「19/18」のような
  /// 表示になるため、必ず現在のレシピと突き合わせて数える。
  int get labFoundCount => kRecipes
      .where((r) => discoveredRecipes.contains(recipeKey(r.inputA, r.inputB)))
      .length;

  /// ラボの卓上に出ているカード＝素材ぜんぶ ＋ ラボで判明した合成物。
  List<GameCard> get labDeck {
    final ids = <String>{for (final c in labMaterials()) c.id};
    for (final r in kRecipes) {
      if (discoveredRecipes.contains(recipeKey(r.inputA, r.inputB))) {
        ids.add(r.output);
      }
    }
    final list = ids.map(cardById).toList();
    list.sort((a, b) => kCards.indexWhere((c) => c.id == a.id)
        .compareTo(kCards.indexWhere((c) => c.id == b.id)));
    return list;
  }

  /// 本編で作ったことのある合成をラボの発見済みへ引き継ぐ。
  /// ラボを開くたびに呼んで安全（べき等）。
  Future<void> seedLabRecipes() async {
    var added = false;
    for (final r in kRecipes) {
      if (!lifetimeDiscovered.contains(r.output)) continue;
      if (discoveredRecipes.add(recipeKey(r.inputA, r.inputB))) added = true;
    }
    if (!added) return;
    await _saveRecords();
    notifyListeners();
  }

  /// ラボでの合成。本編の進行（[discovered] / [moves]）には一切触れず、
  /// 図鑑とレシピ発見だけを記録する。
  ActionResult labCombine(String a, String b) {
    if (a == b) {
      return const ActionResult(ActionOutcome.nothing, '同じカードは組み合わせられない。');
    }
    final r = findRecipe(a, b);
    if (r == null) {
      return const ActionResult(
          ActionOutcome.nothing, 'この2つはうまく噛み合わない…別の組み合わせを試そう。');
    }
    final out = cardById(r.output);
    final isNew = discoveredRecipes.add(recipeKey(r.inputA, r.inputB));
    lifetimeDiscovered.add(r.output);
    _saveRecords();
    notifyListeners();
    if (!isNew) {
      return ActionResult(
          ActionOutcome.alreadyHave, '発見済みのレシピ：${out.name}', card: out);
    }
    final msg =
        r.flavor.isEmpty ? '${out.name}を作った！' : '${r.flavor}\n──「${out.name}」';
    return ActionResult(ActionOutcome.gained, msg, card: out);
  }

  List<GameCard> get deck {
    final list = discovered.map(cardById).toList();
    list.sort((a, b) => kCards.indexWhere((c) => c.id == a.id)
        .compareTo(kCards.indexWhere((c) => c.id == b.id)));
    return list;
  }

  bool has(String cardId) => discovered.contains(cardId);

  String _key(String hotspotId) => '${room.id}/$hotspotId';

  bool isResolved(String hotspotId) => resolved.contains(_key(hotspotId));

  /// 今この部屋で見えている（プレイヤーに表示すべき）ホットスポット。
  List<Hotspot> get visibleHotspots {
    return room.hotspots.where((h) {
      if (h.hiddenInitially && !revealed.contains(_key(h.id))) return false;
      return true;
    }).toList();
  }

  // ---- 操作 ----

  /// 「調べる」または錠への自動解決（必要カードを所持しているとき）。
  /// 錠で必要カードが無いときは [ActionOutcome.nothing] を返す。
  ActionResult tap(Hotspot h) {
    if (isResolved(h.id)) {
      return ActionResult(ActionOutcome.nothing, h.resolveText.isEmpty
          ? 'もう調べ終えた。' : h.resolveText);
    }
    if (h.isLock) {
      if (!has(h.requiredCardId!)) {
        return ActionResult(ActionOutcome.nothing, h.lockedText);
      }
      return _resolve(h, usedCard: cardById(h.requiredCardId!));
    }
    // 調べるだけ
    return _resolve(h);
  }

  /// 錠に対して特定のカードを「使う」。間違っていれば nothing。
  ActionResult useCardOn(Hotspot h, String cardId) {
    if (isResolved(h.id)) {
      return const ActionResult(ActionOutcome.nothing, 'もう開いている。');
    }
    if (!h.isLock) {
      return const ActionResult(ActionOutcome.nothing, 'ここには使えないようだ。');
    }
    if (h.requiredCardId == cardId) {
      return _resolve(h, usedCard: cardById(cardId));
    }
    return ActionResult(ActionOutcome.nothing,
        '${cardById(cardId).name}を使ってみたが、効果がない。');
  }

  ActionResult _resolve(Hotspot h, {GameCard? usedCard}) {
    resolved.add(_key(h.id));
    moves++;
    roomMoves++;
    GameCard? gained;
    if (h.gainCardId != null && !has(h.gainCardId!)) {
      discovered.add(h.gainCardId!);
      lifetimeDiscovered.add(h.gainCardId!);
      gained = cardById(h.gainCardId!);
    }
    for (final id in h.revealIds) {
      revealed.add(_key(id));
    }
    _save();

    if (h.isExit) {
      if (isChallenge) {
        // Challenge session: freeze the timer, hand the result to the
        // main-run state, and end without touching any progression.
        finished = true;
        onChallengeCleared?.call(roomElapsedSeconds, roomMoves, hintLevel);
        return ActionResult(ActionOutcome.escaped, h.resolveText);
      }
      _recordRoomBest();
      if (roomIndex >= kRooms.length - 1) {
        finished = true;
        _save();
        return ActionResult(ActionOutcome.escaped, h.resolveText);
      }
      // 次の部屋へ
      roomIndex++;
      hintLevel = 0;
      _save();
      return ActionResult(ActionOutcome.advanced, h.resolveText);
    }

    notifyListeners();
    final outcome = h.isLock ? ActionOutcome.unlocked : ActionOutcome.gained;
    return ActionResult(outcome, h.resolveText, card: gained);
  }

  /// 2枚のカードを合成。成立すれば新カードを得る。
  ActionResult combine(String a, String b) {
    if (a == b) {
      return const ActionResult(ActionOutcome.nothing, '同じカードは組み合わせられない。');
    }
    final r = findRecipe(a, b);
    if (r == null) {
      return const ActionResult(
          ActionOutcome.nothing, 'この2つはうまく噛み合わない…別の組み合わせを試そう。');
    }
    moves++;
    roomMoves++;
    if (has(r.output)) {
      _save();
      return ActionResult(ActionOutcome.alreadyHave,
          'すでに作ってある：${cardById(r.output).name}', card: cardById(r.output));
    }
    discovered.add(r.output);
    lifetimeDiscovered.add(r.output);
    _save();
    notifyListeners();
    final out = cardById(r.output);
    final msg = r.flavor.isEmpty ? '${out.name}を作った！' : '${r.flavor}\n──「${out.name}」を手に入れた！';
    return ActionResult(ActionOutcome.gained, msg, card: out);
  }

  /// この部屋で次のヒントを開示する。
  /// 開示数はメダル判定に効くため、その場で保存する。
  String? nextHint() {
    final hints = room.hints;
    if (hintLevel >= hints.length) return null;
    final h = hints[hintLevel];
    hintLevel++;
    _save();
    notifyListeners();
    return h;
  }

  /// プレイ画面が計測した経過秒を積む。クリア後（結果画面の滞在中など）は加算しない。
  void addElapsed(int seconds) {
    if (seconds <= 0 || finished) return;
    elapsedSeconds += seconds;
    roomElapsedSeconds += seconds;
    _save();
  }

  /// Shared record path for one room clear, independent of the current
  /// room index. Updates the best time, keeps the highest medal, and
  /// unlocks the true ending once every room has gold. Returns the medal
  /// earned by this run; persisting is left to the caller.
  int recordRoomBest(GameRoom target,
      {required int seconds, required int moves, required int hints}) {
    final prev = bestTimes[target.id];
    if (prev == null || seconds < prev) {
      bestTimes[target.id] = seconds;
    }
    final medal = judgeMedal(target, seconds: seconds, moves: moves, hints: hints);
    if (medal > (bestMedals[target.id] ?? 0)) {
      bestMedals[target.id] = medal;
    }
    if (trueEnded) {
      lifetimeDiscovered.add(kTrueEndCardId);
    }
    return medal;
  }

  /// 部屋クリア時に呼ぶ。所要秒が既存ベストより短ければ更新し、
  /// 今回の成績（秒・手数・ヒント数）でメダルを判定して最高位を残す。
  /// 全部屋金が揃った瞬間に真エンディングの隠しカードを図鑑へ加える。
  void _recordRoomBest() {
    recordRoomBest(room,
        seconds: roomElapsedSeconds, moves: roomMoves, hints: hintLevel);
    roomElapsedSeconds = 0;
    roomMoves = 0;
  }

  /// Apply a challenge clear to the main-run records. Only the cross-run
  /// record keys (bestTimes / bestMedals / codex) are persisted; the main
  /// progression keys are never written from here.
  Future<void> applyChallengeResult(GameRoom target,
      {required int seconds, required int moves, required int hints}) async {
    // Records live on the main run only: a challenge state receives its own
    // result through onChallengeCleared and must never record it itself.
    assert(!isChallenge,
        'applyChallengeResult must be called on the main-run state');
    recordRoomBest(target, seconds: seconds, moves: moves, hints: hints);
    await _saveRecords();
    notifyListeners();
  }

  // ---- 永続化 ----

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    roomIndex = p.getInt('roomIndex') ?? 0;
    discovered
      ..clear()
      ..addAll(p.getStringList('discovered') ?? const []);
    resolved
      ..clear()
      ..addAll(p.getStringList('resolved') ?? const []);
    revealed
      ..clear()
      ..addAll(p.getStringList('revealed') ?? const []);
    moves = p.getInt('moves') ?? 0;
    // 旧バージョンのセーブには無いキー。既定値0＝部屋に入り直した扱い。
    roomMoves = p.getInt('roomMoves') ?? 0;
    hintLevel = p.getInt('hintLevel') ?? 0;
    elapsedSeconds = p.getInt('elapsed') ?? 0;
    roomElapsedSeconds = p.getInt('roomElapsed') ?? 0;
    bestTimes.clear();
    for (final e in p.getStringList('bestTimes') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      final v = i < 0 ? null : int.tryParse(e.substring(i + 1));
      if (v != null) bestTimes[e.substring(0, i)] = v;
    }
    bestMedals.clear();
    for (final e in p.getStringList('bestMedals') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      final v = i < 0 ? null : int.tryParse(e.substring(i + 1));
      if (v != null) bestMedals[e.substring(0, i)] = v;
    }
    finished = p.getBool('finished') ?? false;
    lifetimeDiscovered
      ..clear()
      ..addAll(p.getStringList('lifetimeDiscovered') ?? const [])
      // 既存セーブからの引き継ぎ：現在の所持カードは発見済みとして数える。
      ..addAll(discovered);
    discoveredRecipes
      ..clear()
      ..addAll(p.getStringList('discoveredRecipes') ?? const []);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    // Challenge sessions must never write to the main save keys.
    if (isChallenge) return;
    final p = await SharedPreferences.getInstance();
    await p.setInt('roomIndex', roomIndex);
    await p.setStringList('discovered', discovered.toList());
    await p.setStringList('resolved', resolved.toList());
    await p.setStringList('revealed', revealed.toList());
    await p.setInt('moves', moves);
    await p.setInt('roomMoves', roomMoves);
    await p.setInt('hintLevel', hintLevel);
    await p.setInt('elapsed', elapsedSeconds);
    await p.setInt('roomElapsed', roomElapsedSeconds);
    await p.setStringList('bestTimes',
        [for (final e in bestTimes.entries) '${e.key}:${e.value}']);
    await p.setStringList('bestMedals',
        [for (final e in bestMedals.entries) '${e.key}:${e.value}']);
    await p.setBool('finished', finished);
    await p.setStringList('lifetimeDiscovered', lifetimeDiscovered.toList());
    await p.setStringList('discoveredRecipes', discoveredRecipes.toList());
  }

  /// Persist only the cross-run record keys. Used when applying a
  /// challenge result so the main progression save stays untouched.
  Future<void> _saveRecords() async {
    // Same invariant as _save(): a challenge session writes no key at all.
    // Guarded here too so the rule holds without relying on call sites.
    if (isChallenge) return;
    final p = await SharedPreferences.getInstance();
    await p.setStringList('bestTimes',
        [for (final e in bestTimes.entries) '${e.key}:${e.value}']);
    await p.setStringList('bestMedals',
        [for (final e in bestMedals.entries) '${e.key}:${e.value}']);
    await p.setStringList('lifetimeDiscovered', lifetimeDiscovered.toList());
    await p.setStringList('discoveredRecipes', discoveredRecipes.toList());
  }

  Future<void> reset() async {
    roomIndex = 0;
    discovered.clear();
    resolved.clear();
    revealed.clear();
    moves = 0;
    roomMoves = 0;
    hintLevel = 0;
    elapsedSeconds = 0;
    // bestTimes / bestMedals / lifetimeDiscovered / discoveredRecipes は
    // 挑戦をまたぐ記録なので消さない
    roomElapsedSeconds = 0;
    finished = false;
    await _save();
    notifyListeners();
  }
}
