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
  // 進行状況
  int roomIndex = 0;
  final Set<String> discovered = {}; // 所持カード id
  final Set<String> resolved = {}; // 解決済みホットスポット id（部屋接頭辞付き）
  final Set<String> revealed = {}; // 出現させた隠しホットスポット id（部屋接頭辞付き）
  int moves = 0;
  int hintLevel = 0; // 現在の部屋で開示したヒント数
  bool finished = false; // 全部屋クリア
  int elapsedSeconds = 0; // クリアまでの累計秒（簡易計測）
  int roomElapsedSeconds = 0; // 現在の部屋に入ってからの秒数
  final Map<String, int> bestTimes = {}; // 部屋id → ベスト秒（リセット後も残す）
  /// これまでに一度でも入手・合成したカード（図鑑用。リセット後も残す）。
  final Set<String> lifetimeDiscovered = {};
  bool _loaded = false;

  bool get loaded => _loaded;
  GameRoom get room => kRooms[roomIndex.clamp(0, kRooms.length - 1)];
  bool get hasSave => discovered.isNotEmpty || resolved.isNotEmpty || roomIndex > 0;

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
  String? nextHint() {
    final hints = room.hints;
    if (hintLevel >= hints.length) return null;
    final h = hints[hintLevel];
    hintLevel++;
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

  /// 部屋クリア時に呼ぶ。所要秒が既存ベストより短ければ更新し、部屋内経過を戻す。
  void _recordRoomBest() {
    final prev = bestTimes[room.id];
    if (prev == null || roomElapsedSeconds < prev) {
      bestTimes[room.id] = roomElapsedSeconds;
    }
    roomElapsedSeconds = 0;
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
    elapsedSeconds = p.getInt('elapsed') ?? 0;
    roomElapsedSeconds = p.getInt('roomElapsed') ?? 0;
    bestTimes.clear();
    for (final e in p.getStringList('bestTimes') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      final v = i < 0 ? null : int.tryParse(e.substring(i + 1));
      if (v != null) bestTimes[e.substring(0, i)] = v;
    }
    finished = p.getBool('finished') ?? false;
    lifetimeDiscovered
      ..clear()
      ..addAll(p.getStringList('lifetimeDiscovered') ?? const [])
      // 既存セーブからの引き継ぎ：現在の所持カードは発見済みとして数える。
      ..addAll(discovered);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('roomIndex', roomIndex);
    await p.setStringList('discovered', discovered.toList());
    await p.setStringList('resolved', resolved.toList());
    await p.setStringList('revealed', revealed.toList());
    await p.setInt('moves', moves);
    await p.setInt('elapsed', elapsedSeconds);
    await p.setInt('roomElapsed', roomElapsedSeconds);
    await p.setStringList('bestTimes',
        [for (final e in bestTimes.entries) '${e.key}:${e.value}']);
    await p.setBool('finished', finished);
    await p.setStringList('lifetimeDiscovered', lifetimeDiscovered.toList());
  }

  Future<void> reset() async {
    roomIndex = 0;
    discovered.clear();
    resolved.clear();
    revealed.clear();
    moves = 0;
    hintLevel = 0;
    elapsedSeconds = 0;
    roomElapsedSeconds = 0; // bestTimes / lifetimeDiscovered は挑戦をまたぐ記録なので消さない
    finished = false;
    await _save();
    notifyListeners();
  }
}
