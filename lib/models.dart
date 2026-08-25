// LOCKD: THE ROOM — core data models.
//
// 合成（A+B=C）エンジンは、各カードに付与した property tag と
// 明示的なレシピ表で駆動する独自設計。既存ボードゲームのカード
// ルール体系には依存しない。

/// 入手・合成できるアイテムカード。
class GameCard {
  final String id;
  final String name;
  final String emoji;
  final String desc;

  /// 合成エンジンが参照するプロパティタグ（例: metal, fire, tool, key）。
  final List<String> tags;

  /// 合成で作られたカードか（図鑑で区別表示する）。
  final bool crafted;

  const GameCard({
    required this.id,
    required this.name,
    required this.emoji,
    required this.desc,
    this.tags = const [],
    this.crafted = false,
  });
}

/// 2枚のカードを組み合わせて新しいカードを生む規則。順不同。
class Recipe {
  final String inputA;
  final String inputB;
  final String output;

  /// 合成成立時に表示する一言（演出用）。
  final String flavor;

  const Recipe({
    required this.inputA,
    required this.inputB,
    required this.output,
    this.flavor = '',
  });

  bool matches(String x, String y) =>
      (inputA == x && inputB == y) || (inputA == y && inputB == x);
}

/// 部屋の中の調べられる場所 / 仕掛け。
class Hotspot {
  final String id;
  final String label;
  final String emoji;

  /// 部屋背景内の相対位置 (0.0〜1.0)。
  final double dx;
  final double dy;

  /// null なら「調べる」だけで解決。値があれば、その card を使うと解錠する錠。
  final String? requiredCardId;

  /// 解決時に手に入るカード（null=なし）。
  final String? gainCardId;

  /// 解決時に出現させる隠しホットスポットのid。
  final List<String> revealIds;

  /// 解決すると次の部屋へ進む出口か。
  final bool isExit;

  /// 最初は隠れていて、他のホットスポット解決で出現するか。
  final bool hiddenInitially;

  /// 調べたとき / 解錠したときに出す本文。
  final String resolveText;

  /// 錠で、まだ必要カードを持っていない / 間違ったカードを使ったときの本文。
  final String lockedText;

  const Hotspot({
    required this.id,
    required this.label,
    required this.emoji,
    required this.dx,
    required this.dy,
    this.requiredCardId,
    this.gainCardId,
    this.revealIds = const [],
    this.isExit = false,
    this.hiddenInitially = false,
    this.resolveText = '',
    this.lockedText = '',
  });

  bool get isLock => requiredCardId != null;
}

/// 1部屋（=1ステージ）。
class GameRoom {
  final String id;
  final String name;
  final String subtitle;
  final String intro;

  /// 単独で再挑戦（チャレンジ）に入ったときの導入文。[intro] は前の部屋から
  /// 来た前提の地の文なので、タイトルから直接入る場合はこちらを使う。
  /// 空なら [intro] にフォールバックする。
  final String challengeIntro;

  final List<Hotspot> hotspots;

  /// 段階的に開示するヒント。
  final List<String> hints;

  /// メダル評価の基準手数（意図ルート通りに解いたときの最短操作数）。
  final int parMoves;

  /// 金メダルの制限秒数。銀メダルはこの2倍を上限とする。
  final int goldTimeSeconds;

  const GameRoom({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.intro,
    this.challengeIntro = '',
    required this.hotspots,
    this.hints = const [],
    this.parMoves = 12,
    this.goldTimeSeconds = 360,
  });

  Hotspot? hotspot(String id) {
    for (final h in hotspots) {
      if (h.id == id) return h;
    }
    return null;
  }
}
