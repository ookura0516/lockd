// LOCKD: THE ROOM — content catalog（カード・レシピ・部屋データ）。
// データ駆動なので、ここに追記するだけで部屋やレシピを拡張できる。

import '../models.dart';

/// 全カード図鑑。id をキーに参照する。
const List<GameCard> kCards = [
  // ---- Room 1: 鉄錆の独房 ----
  GameCard(id: 'wire', name: '針金', emoji: '🧷', tags: ['metal', 'thin'],
      desc: 'ベッドの下に落ちていた、錆びた針金。細いが丈夫だ。'),
  GameCard(id: 'stick', name: '木の棒', emoji: '🪵', tags: ['wood', 'haft'],
      desc: '部屋の隅に立てかけられていた短い木の棒。'),
  GameCard(id: 'rag', name: 'ぼろ布', emoji: '🧵', tags: ['cloth'],
      desc: 'フックに掛かっていた、油染みのある布きれ。'),
  GameCard(id: 'flint', name: '火打石', emoji: '🪨', tags: ['stone', 'spark'],
      desc: '床の割れ目で見つけた、叩けば火花を散らせそうな石。'),
  GameCard(id: 'lockpick', name: '開錠ピック', emoji: '🛠️', crafted: true,
      tags: ['tool', 'metal'],
      desc: '針金を木の棒の先に巻きつけた即席のピッキング道具。'),
  GameCard(id: 'oil', name: 'ランプ油', emoji: '🛢️', tags: ['oil', 'fuel'],
      desc: '戸棚の奥にあった、半分残ったランプ油の瓶。'),
  GameCard(id: 'oilyrag', name: '油染み布', emoji: '🧴', crafted: true,
      tags: ['cloth', 'fuel'],
      desc: 'ぼろ布にランプ油をたっぷり染み込ませた。よく燃えそうだ。'),
  GameCard(id: 'torch_unlit', name: '松明（未点火）', emoji: '🕯️', crafted: true,
      tags: ['haft', 'fuel'],
      desc: '油染み布を棒に巻きつけた。火種があれば燃えるはずだ。'),
  GameCard(id: 'torch', name: '燃える松明', emoji: '🔥', crafted: true,
      tags: ['fire', 'light'],
      desc: '赤々と燃える松明。暗がりを照らせる。'),
  GameCard(id: 'key1', name: '独房の鍵', emoji: '🔑', tags: ['key'],
      desc: '通気口の奥に隠されていた、重い鉄の鍵。'),

  // ---- Room 2: 灯火の書斎 ----
  GameCard(id: 'string', name: '長い紐', emoji: '🧶', tags: ['cord'],
      desc: '本のあいだに挟まれていた、丈夫で長い紐。'),
  GameCard(id: 'magnet', name: '馬蹄磁石', emoji: '🧲', tags: ['metal', 'magnet'],
      desc: '机の引き出しにあった馬蹄形の磁石。よく鉄を引きつける。'),
  GameCard(id: 'magnetline', name: '磁石の釣り具', emoji: '🎣', crafted: true,
      tags: ['tool', 'magnet', 'cord'],
      desc: '紐の先に磁石を結んだ。狭い隙間の金属を釣り上げられる。'),
  GameCard(id: 'safekey', name: '金庫の小鍵', emoji: '🗝️', tags: ['key'],
      desc: '排水溝の奥から釣り上げた、小さな真鍮の鍵。'),
  GameCard(id: 'bluebook', name: '青い本', emoji: '📘', tags: ['clue'],
      desc: '余白に走り書き ── 「左上と右下： 7と9」。'),
  GameCard(id: 'redbook', name: '赤い本', emoji: '📕', tags: ['clue'],
      desc: '余白に走り書き ── 「右上と左下： 2と4」。'),
  GameCard(id: 'code', name: 'ダイヤルの番号', emoji: '🔢', crafted: true,
      tags: ['clue', 'code'],
      desc: '二冊の数字を盤面に並べると 7・2・4・9。これがダイヤルの番号だ。'),
  GameCard(id: 'key2', name: '書斎の鍵', emoji: '🔑', tags: ['key'],
      desc: '金庫の中で眠っていた、次の間へ続く鍵。'),

  // ---- Room 3: 時計塔の最上階 ----
  GameCard(id: 'gear', name: '真鍮の歯車', emoji: '⚙️', tags: ['metal', 'gear'],
      desc: '床に転がっていた、欠けのない真鍮の歯車。'),
  GameCard(id: 'handle', name: '金属の取っ手', emoji: '🔧', tags: ['metal', 'haft'],
      desc: '壊れた窓枠から外した、L字の金属の取っ手。'),
  GameCard(id: 'crank', name: 'クランク', emoji: '🛞', crafted: true,
      tags: ['tool', 'gear'],
      desc: '歯車に取っ手を差し込んだ。これで重い機構を回せる。'),
  GameCard(id: 'rope', name: '古いロープ', emoji: '🪢', tags: ['cord', 'strong'],
      desc: '壁際にとぐろを巻いていた、太く長いロープ。'),
  GameCard(id: 'hook', name: '鉄の鉤', emoji: '🪝', tags: ['metal', 'hook'],
      desc: '壁の装飾から外した、頑丈な鉄の鉤。'),
  GameCard(id: 'grapnel', name: '鉤縄', emoji: '🧗', crafted: true,
      tags: ['tool', 'cord', 'hook'],
      desc: 'ロープの先に鉄の鉤を結んだ。高所から降りられる脱出具だ。'),
  GameCard(id: 'oilcan', name: '油差し', emoji: '🛢️', tags: ['oil'],
      desc: '棚の隅で見つけた、まだ中身の残る機械油の油差し。'),

  // ---- Room 4: 水没した貯水路 ----
  GameCard(id: 'pipe', name: '鉄パイプ', emoji: '🔩', tags: ['metal', 'haft'],
      desc: '崩れた壁から抜き取った、腕ほどの長さの鉄パイプ。'),
  GameCard(id: 'bucket', name: '木のバケツ', emoji: '🪣', tags: ['vessel'],
      desc: '通路の窪みに転がっていた、たがの緩んだ木のバケツ。'),
  GameCard(id: 'valvewheel', name: '弁のハンドル', emoji: '☸️', tags: ['metal', 'gear'],
      desc: '水底から釣り上げた、排水弁のハンドル。単体では固くて回らない。'),
  GameCard(id: 'valvebar', name: 'てこ付きハンドル', emoji: '🛞', crafted: true,
      tags: ['tool', 'metal'],
      desc: 'ハンドルに鉄パイプを差し込んだ。これなら固着した弁も回せる。'),
  GameCard(id: 'rustykey', name: '錆びついた鍵', emoji: '🗝️', tags: ['key', 'rust'],
      desc: '泥の底からすくい上げた鍵。錆で固まって回りそうにない。'),
  GameCard(id: 'cisternkey', name: '油を差した鍵', emoji: '🔑', crafted: true,
      tags: ['key'],
      desc: '錆びた鍵に機械油を染み込ませた。これなら回るはずだ。'),

  // ---- Room 5: 屋上の温室 ----
  GameCard(id: 'seed', name: '種の袋', emoji: '🌱', tags: ['plant'],
      desc: '作業台に置かれた紙袋。ラベルには見たことのない蔓草の名。'),
  GameCard(id: 'wateringcan', name: '空のじょうろ', emoji: '🚿', tags: ['vessel'],
      desc: '棚から下ろしたブリキのじょうろ。中は空だ。'),
  GameCard(id: 'fertilizer', name: '培養土', emoji: '🪴', tags: ['plant', 'soil'],
      desc: '土嚢の山から掻き出した、黒く肥えた培養土。'),
  GameCard(id: 'fullcan', name: '水を汲んだじょうろ', emoji: '💧', tags: ['water'],
      desc: '雨水の樽からたっぷり水を汲んだ。'),
  GameCard(id: 'seedbed', name: '仕込んだ種床', emoji: '🌰', crafted: true,
      tags: ['plant', 'soil'],
      desc: '培養土に種を蒔いた。あとは水をやるだけだ。'),
  GameCard(id: 'vine', name: '芽吹いた蔓', emoji: '🌿', crafted: true,
      tags: ['plant', 'climb'],
      desc: '水をやった途端に伸び始めた蔓。この温室の土は、どこかおかしい。'),
  GameCard(id: 'skykey', name: '天窓の鍵', emoji: '🔑', tags: ['key'],
      desc: 'ガラスの陳列箱に飾られていた、細長い真鍮の鍵。'),

  // ---- 隠しレシピ（クリアには不要。図鑑を埋めるための発見要素） ----
  GameCard(id: 'compass', name: '即席コンパス', emoji: '🧭', crafted: true,
      tags: ['tool', 'magnet'],
      desc: '磁石で撫でた針金を浮かべた即席の方位磁石。北がどちらか、もう迷わない。'),
  GameCard(id: 'sparkshower', name: '火花打ち', emoji: '💥', crafted: true,
      tags: ['spark', 'metal'],
      desc: '鉄パイプに火打石を打ちつけると盛大に火花が散る。囚われの身の花火だ。'),
  GameCard(id: 'banner', name: '結び旗', emoji: '🚩', crafted: true,
      tags: ['cloth', 'cord'],
      desc: 'ぼろ布を紐に結んだ。誰かに見つけてもらうための、ささやかな目印。'),
  GameCard(id: 'pendulum', name: '真鍮の振り子', emoji: '🕰️', crafted: true,
      tags: ['gear', 'cord'],
      desc: '歯車を紐で吊るした振り子。時計塔の鼓動が、手のひらで揺れている。'),
  GameCard(id: 'lantern', name: 'バケツランタン', emoji: '🏮', crafted: true,
      tags: ['fire', 'vessel'],
      desc: 'バケツに松明を立てた即席ランタン。持ち歩くには少々かさばる。'),
  GameCard(id: 'garland', name: '蔓の花冠', emoji: '🌸', crafted: true,
      tags: ['plant', 'cloth'],
      desc: '芽吹いた蔓に布を編み込んだ小さな冠。脱出の記念にひとつ。'),

  // ---- 真エンディング（全部屋・金メダル）でのみ手に入る記念カード ----
  GameCard(id: 'masterwatch', name: '黄金の懐中時計', emoji: '⌚',
      tags: ['gold', 'memory'],
      desc: '完璧な脱出の先、扉の外に落ちていた金時計。'
          '蓋の裏に刻まれた頭文字は──あなた自身のものだ。'),
];

/// 真エンディング（全部屋・金メダル）で図鑑に加わるカードの id。
const String kTrueEndCardId = 'masterwatch';

/// 隠しレシピの成果物。図鑑では「？？？（隠しレシピ）」として予告する。
const Set<String> kHiddenCardIds = {
  'compass', 'sparkshower', 'banner', 'pendulum', 'lantern', 'garland',
};

/// 全レシピ（A+B=C、順不同）。
const List<Recipe> kRecipes = [
  // Room 1
  Recipe(inputA: 'wire', inputB: 'stick', output: 'lockpick',
      flavor: '針金を棒の先にきつく巻きつけた。'),
  Recipe(inputA: 'rag', inputB: 'oil', output: 'oilyrag',
      flavor: '布に油がじゅうぶん染み込んだ。'),
  Recipe(inputA: 'oilyrag', inputB: 'stick', output: 'torch_unlit',
      flavor: '油染み布を棒に巻いて松明の形になった。'),
  Recipe(inputA: 'torch_unlit', inputB: 'flint', output: 'torch',
      flavor: '火打石の火花が油に燃え移った ── 松明に火が灯る。'),
  // Room 2
  Recipe(inputA: 'string', inputB: 'magnet', output: 'magnetline',
      flavor: '紐の先に磁石をしっかり結んだ。'),
  Recipe(inputA: 'bluebook', inputB: 'redbook', output: 'code',
      flavor: '二冊の数字が、ひとつの番号として浮かび上がった。'),
  // Room 3
  Recipe(inputA: 'gear', inputB: 'handle', output: 'crank',
      flavor: '歯車と取っ手が噛み合い、クランクになった。'),
  Recipe(inputA: 'rope', inputB: 'hook', output: 'grapnel',
      flavor: 'ロープの先で鉤がしっかり結ばれた。'),
  // Room 4
  Recipe(inputA: 'valvewheel', inputB: 'pipe', output: 'valvebar',
      flavor: 'ハンドルの軸に鉄パイプが噛んだ。これでてこが効く。'),
  Recipe(inputA: 'rustykey', inputB: 'oilcan', output: 'cisternkey',
      flavor: '錆に油が回り、鍵の歯がわずかに動いた。'),
  // Room 5
  Recipe(inputA: 'seed', inputB: 'fertilizer', output: 'seedbed',
      flavor: '培養土に種を蒔いた。土がかすかに熱を持っている。'),
  Recipe(inputA: 'seedbed', inputB: 'fullcan', output: 'vine',
      flavor: '水が染みた瞬間、種は音を立てて芽を吹いた。'),

  // ---- 隠しレシピ（進行には不要） ----
  Recipe(inputA: 'wire', inputB: 'magnet', output: 'compass',
      flavor: '磁石で針金を根気よく撫でると、針はゆっくり北を向いた。'),
  Recipe(inputA: 'flint', inputB: 'pipe', output: 'sparkshower',
      flavor: '打ちつけた瞬間、闇に火花が散った。'),
  Recipe(inputA: 'rag', inputB: 'string', output: 'banner',
      flavor: '布切れが風にはためく。小さな旗のできあがりだ。'),
  Recipe(inputA: 'gear', inputB: 'string', output: 'pendulum',
      flavor: '吊るした歯車が、時を刻むように揺れはじめた。'),
  Recipe(inputA: 'torch', inputB: 'bucket', output: 'lantern',
      flavor: 'バケツの中で炎が守られ、安定した明かりになった。'),
  Recipe(inputA: 'vine', inputB: 'rag', output: 'garland',
      flavor: '蔓と布を編み込むと、思いがけず可憐な輪になった。'),
];

/// Prerequisite cards for re-challenging a single room: cards found or
/// crafted in EARLIER rooms that the room cannot be solved without.
/// Granted automatically when a challenge session starts.
/// Derivation: cistern needs magnetline (waterbed lock) and oilcan
/// (cisternkey = rustykey + oilcan); glasshouse needs lockpick (display
/// case lock). cell / study / tower are self-contained.
const Map<String, List<String>> kChallengePrereqCards = {
  'cell': [],
  'study': [],
  'tower': [],
  'cistern': ['magnetline', 'oilcan'],
  'glasshouse': ['lockpick'],
};

/// 全部屋。順番に攻略していく。
const List<GameRoom> kRooms = [
  // ===== Room 1 =====
  GameRoom(
    id: 'cell',
    name: '鉄錆の独房',
    subtitle: 'THE RUSTED CELL',
    intro:
        '目を覚ますと、冷たい石壁の独房だった。ここに来た記憶はない。\n'
        '──とにかく、出口を探そう。あたりを調べ、使えそうな物を組み合わせるんだ。',
    challengeIntro:
        '錆びた扉が、背後でもう一度閉まった。石壁も床の割れ目も、記憶のままだ。\n'
        '──今度は迷わず、最短で鉄の扉まで。',
    parMoves: 11, // 4調査 + 4合成 + 戸棚 + 通気口 + 扉
    goldTimeSeconds: 420,
    hints: [
      'まずは部屋の四隅をくまなく調べよう。ベッド・隅・フック・床の割れ目に何かある。',
      '「針金」と「木の棒」を合成すると、戸棚を開ける道具になる。',
      '松明は段階的に作る：ぼろ布＋ランプ油 → ＋木の棒 → ＋火打石。火打石で火を点ける。',
      '燃える松明で暗い通気口を照らせば、独房の鍵が見つかる。それで鉄の扉を開けよう。',
    ],
    hotspots: [
      Hotspot(id: 'bed', label: 'ベッド', emoji: '🛏️', dx: 0.22, dy: 0.62,
          gainCardId: 'wire',
          resolveText: 'ベッドの下を探ると、錆びた針金が落ちていた。'),
      Hotspot(id: 'corner', label: '部屋の隅', emoji: '🪵', dx: 0.82, dy: 0.70,
          gainCardId: 'stick',
          resolveText: '隅に短い木の棒が立てかけられていた。'),
      Hotspot(id: 'hook', label: '壁のフック', emoji: '🪝', dx: 0.52, dy: 0.26,
          gainCardId: 'rag',
          resolveText: 'フックに油染みのぼろ布が掛かっていた。'),
      Hotspot(id: 'crack', label: '床の割れ目', emoji: '🪨', dx: 0.38, dy: 0.82,
          gainCardId: 'flint',
          resolveText: '床の割れ目に火打石が挟まっていた。'),
      Hotspot(id: 'cabinet', label: '鍵のかかった戸棚', emoji: '🗄️', dx: 0.15, dy: 0.34,
          requiredCardId: 'lockpick', gainCardId: 'oil',
          resolveText: 'ピックで錠が外れた。中にランプ油の瓶があった。',
          lockedText: '戸棚には小さな錠がかかっている。針のような道具がいる。'),
      Hotspot(id: 'vent', label: '暗い通気口', emoji: '🕳️', dx: 0.86, dy: 0.30,
          requiredCardId: 'torch', gainCardId: 'key1',
          resolveText: '松明で照らすと、奥に重い鉄の鍵が隠されていた。',
          lockedText: '通気口の奥は真っ暗だ。明かりがなければ何も見えない。'),
      Hotspot(id: 'door1', label: '鉄の扉', emoji: '🚪', dx: 0.50, dy: 0.50,
          requiredCardId: 'key1', isExit: true,
          resolveText: '鍵が回り、重い鉄の扉が軋みながら開いた──。',
          lockedText: '頑丈な鉄の扉。鍵穴がある。'),
    ],
  ),

  // ===== Room 2 =====
  GameRoom(
    id: 'study',
    name: '灯火の書斎',
    subtitle: 'THE CANDLELIT STUDY',
    intro:
        '扉の先は、埃をかぶった書斎だった。本棚、古い机、そして壁には固く閉ざされた金庫。\n'
        '金庫の中に、次へ進む鍵があるはずだ。',
    challengeIntro:
        '燭台の火が、また書斎を照らしている。金庫の錠は元通りに閉じていた。\n'
        '──番号を覚えていても、道具は拾い直すしかない。',
    parMoves: 10, // 4調査 + 2合成 + 排水溝 + 金庫 + ダイヤル + 扉
    goldTimeSeconds: 360,
    hints: [
      '机・引き出し・本棚を調べよう。青い本と赤い本の数字が鍵になる。',
      '「長い紐」と「馬蹄磁石」を合成すれば、排水溝の金属を釣り上げられる。',
      '排水溝から金庫の小鍵が手に入る。まず金庫の鍵穴を開けるとダイヤルが現れる。',
      '青い本＋赤い本を合成すると、ダイヤルの番号が分かる。それで金庫が開く。',
    ],
    hotspots: [
      Hotspot(id: 'desk', label: '古い机', emoji: '🪑', dx: 0.24, dy: 0.66,
          gainCardId: 'string',
          resolveText: '机の上の本のあいだに、長い紐が挟まっていた。'),
      Hotspot(id: 'drawer', label: '机の引き出し', emoji: '🗄️', dx: 0.30, dy: 0.82,
          gainCardId: 'magnet',
          resolveText: '引き出しの奥に馬蹄形の磁石があった。'),
      Hotspot(id: 'bluebook', label: '青い本', emoji: '📘', dx: 0.70, dy: 0.28,
          gainCardId: 'bluebook',
          resolveText: '青い本の余白に数字の走り書きがある。'),
      Hotspot(id: 'redbook', label: '赤い本', emoji: '📕', dx: 0.84, dy: 0.40,
          gainCardId: 'redbook',
          resolveText: '赤い本の余白にも数字の走り書きがある。'),
      Hotspot(id: 'grate', label: '床の排水溝', emoji: '🕳️', dx: 0.50, dy: 0.86,
          requiredCardId: 'magnetline', gainCardId: 'safekey',
          resolveText: '釣り具を垂らすと、小さな鍵が磁石に吸いついて上がってきた。',
          lockedText: '排水溝の奥で金属が光っている。手は届かない。'),
      Hotspot(id: 'safe', label: '壁の金庫', emoji: '🔒', dx: 0.20, dy: 0.32,
          requiredCardId: 'safekey', revealIds: ['safedial'],
          resolveText: '小鍵で外蓋が外れ、奥にダイヤル錠が現れた。',
          lockedText: '重厚な金庫。まず鍵穴を開ける必要がありそうだ。'),
      Hotspot(id: 'safedial', label: '金庫のダイヤル', emoji: '🔢', dx: 0.20, dy: 0.50,
          hiddenInitially: true,
          requiredCardId: 'code', gainCardId: 'key2',
          resolveText: '番号を合わせると、かちりと金庫が開いた。中に鍵があった。',
          lockedText: '四桁のダイヤル錠。正しい番号が要る。'),
      Hotspot(id: 'door2', label: '書斎の扉', emoji: '🚪', dx: 0.52, dy: 0.50,
          requiredCardId: 'key2', isExit: true,
          resolveText: '鍵が回り、扉の向こうに螺旋階段が見えた──。',
          lockedText: '次の間へ続く扉。鍵がかかっている。'),
    ],
  ),

  // ===== Room 3 =====
  GameRoom(
    id: 'tower',
    name: '時計塔の最上階',
    subtitle: 'THE CLOCK TOWER',
    intro:
        '螺旋階段を上りきると、巨大な歯車が眠る時計塔の最上階に出た。\n'
        '高い窓の外は夜の街。ここから地上へ降りれば──脱出だ。',
    challengeIntro:
        '歯車はまた眠りに戻っていた。夜の街も、あのときと同じ位置にある。\n'
        '──もう一度、この塔を降りる。',
    parMoves: 10, // 5調査 + 2合成 + 大時計 + 差込口 + 高窓
    goldTimeSeconds: 360,
    hints: [
      '床・壊れた窓・ロープ・壁の装飾・棚を調べて部品を集めよう。',
      '「真鍮の歯車」＋「金属の取っ手」でクランクを作れる。',
      '止まった大時計は錆びついている。まず油差しで機構に油を差そう。',
      'クランクで機構を回すと高窓が開く。ロープ＋鉄の鉤で作った鉤縄で降りれば脱出だ。',
    ],
    hotspots: [
      Hotspot(id: 'floor3', label: '床', emoji: '⚙️', dx: 0.30, dy: 0.80,
          gainCardId: 'gear',
          resolveText: '床に真鍮の歯車が転がっていた。'),
      Hotspot(id: 'window_broken', label: '壊れた窓枠', emoji: '🪟', dx: 0.80, dy: 0.30,
          gainCardId: 'handle',
          resolveText: '壊れた窓枠から金属の取っ手を外した。'),
      Hotspot(id: 'coil', label: '巻かれたロープ', emoji: '🪢', dx: 0.18, dy: 0.62,
          gainCardId: 'rope',
          resolveText: '壁際に太いロープがとぐろを巻いていた。'),
      Hotspot(id: 'decor', label: '壁の装飾', emoji: '✨', dx: 0.62, dy: 0.22,
          gainCardId: 'hook',
          resolveText: '壁の装飾から頑丈な鉄の鉤を外した。'),
      Hotspot(id: 'shelf3', label: '古い棚', emoji: '🗄️', dx: 0.85, dy: 0.66,
          gainCardId: 'oilcan',
          resolveText: '棚の隅に、中身の残った油差しがあった。'),
      Hotspot(id: 'clock', label: '止まった大時計', emoji: '🕰️', dx: 0.48, dy: 0.40,
          requiredCardId: 'oilcan', revealIds: ['crankslot'],
          resolveText: '錆びた機構に油を差すと、歯車がわずかに動くようになった。',
          lockedText: '巨大な時計の機構は錆びついて固まっている。'),
      Hotspot(id: 'crankslot', label: '機構の差込口', emoji: '🛞', dx: 0.48, dy: 0.56,
          hiddenInitially: true,
          requiredCardId: 'crank', revealIds: ['hatch'],
          resolveText: 'クランクを差して回すと、歯車が連動し──頭上の高窓が開いた！',
          lockedText: '機構に四角い差込口がある。回す道具が要る。'),
      Hotspot(id: 'hatch', label: '開いた高窓', emoji: '🪟', dx: 0.50, dy: 0.16,
          hiddenInitially: true,
          requiredCardId: 'grapnel', isExit: true,
          resolveText: '鉤縄を高窓に掛け、夜風の中をロープづたいに降りていく──。',
          lockedText: '高窓は開いたが、地上ははるか下だ。降りる手段が要る。'),
    ],
  ),

  // ===== Room 4 =====
  GameRoom(
    id: 'cistern',
    name: '水没した貯水路',
    subtitle: 'THE FLOODED CISTERN',
    intro:
        'ロープを伝って降りた先は、地上ではなかった。膝まで水に浸かった石造りの貯水路。\n'
        '水位を下げないと、この先へは進めそうにない。',
    challengeIntro:
        '貯水路はまた膝まで水に沈んでいる。手元にあるのは、前の部屋で使った道具だけ。\n'
        '──水位を下げるところから、やり直しだ。',
    parMoves: 8, // 2調査 + 2合成 + 水底 + 排水弁 + 泥底 + 扉
    goldTimeSeconds: 300,
    hints: [
      '崩れた壁と通路の窪みを調べよう。鉄パイプと木のバケツが手に入る。',
      '水底で何かが光っている。書斎で作った「磁石の釣り具」がまだ使えるはずだ。',
      '「弁のハンドル」は固くて素手では回らない。鉄パイプを差し込んでてこにしよう。',
      '水位が下がったら泥をバケツですくう。出てきた錆びた鍵には、時計塔の油差しを。',
    ],
    hotspots: [
      Hotspot(id: 'rubble', label: '崩れた壁', emoji: '🧱', dx: 0.22, dy: 0.34,
          gainCardId: 'pipe',
          resolveText: '崩れた壁の隙間から、腕ほどの鉄パイプを抜き取った。'),
      Hotspot(id: 'nook', label: '通路の窪み', emoji: '🪣', dx: 0.80, dy: 0.62,
          gainCardId: 'bucket',
          resolveText: '窪みに木のバケツが転がっていた。'),
      Hotspot(id: 'waterbed', label: '水底のきらめき', emoji: '💧', dx: 0.52, dy: 0.80,
          requiredCardId: 'magnetline', gainCardId: 'valvewheel',
          resolveText: '釣り具を沈めると、鉄のハンドルが磁石に吸いついてきた。',
          lockedText: '濁った水の底で金属が光っている。手を入れても届かない。'),
      Hotspot(id: 'valve', label: '錆びた排水弁', emoji: '🛞', dx: 0.16, dy: 0.66,
          requiredCardId: 'valvebar', revealIds: ['mud', 'lowdoor'],
          resolveText: 'てこを効かせて回すと弁が開き、渦を巻いて水が引いていく──。',
          lockedText: '大きな排水弁。ハンドルの軸だけが残っていて、素手では回せない。'),
      Hotspot(id: 'mud', label: '露わになった泥底', emoji: '🕳️', dx: 0.62, dy: 0.86,
          hiddenInitially: true,
          requiredCardId: 'bucket', gainCardId: 'rustykey',
          resolveText: 'バケツで泥をすくうと、底から錆びついた鍵が出てきた。',
          lockedText: '泥が深い。素手ではかき分けられない。'),
      Hotspot(id: 'lowdoor', label: '水門の扉', emoji: '🚪', dx: 0.50, dy: 0.46,
          hiddenInitially: true,
          requiredCardId: 'cisternkey', isExit: true,
          resolveText: '油の回った鍵が回り、水門の扉が重い音を立てて開いた──。',
          lockedText: '水が引いて現れた鉄の扉。鍵穴は錆で埋まりかけている。'),
    ],
  ),

  // ===== Room 5 =====
  GameRoom(
    id: 'glasshouse',
    name: '屋上の温室',
    subtitle: 'THE ROOFTOP GLASSHOUSE',
    intro:
        '水門の先の階段を上りきると、月明かりのガラス屋根の下に出た。屋上の温室だ。\n'
        '天窓の向こうに夜空が見える。あれを開ければ、今度こそ外だ。',
    challengeIntro:
        '月明かりがガラス屋根を白く濡らしている。天窓は、また固く閉じていた。\n'
        '──最後の錠を、もう一度。',
    parMoves: 9, // 3調査 + 2合成 + 樽 + 陳列箱 + 格子 + 天窓
    goldTimeSeconds: 300,
    hints: [
      '作業台・棚・土嚢の山を調べよう。種・じょうろ・培養土が揃う。',
      '雨水の樽にじょうろを浸せば水が汲める。',
      '培養土＋種で種床を作り、水を汲んだじょうろをかけると蔓が芽吹く。',
      'ガラスの陳列箱は独房で作った開錠ピックで開く。蔓を格子に這わせてから天窓へ。',
    ],
    hotspots: [
      Hotspot(id: 'bench', label: '作業台', emoji: '🪑', dx: 0.24, dy: 0.64,
          gainCardId: 'seed',
          resolveText: '作業台の上に、蔓草の種の袋が置かれていた。'),
      Hotspot(id: 'shelf5', label: '道具棚', emoji: '🗄️', dx: 0.82, dy: 0.36,
          gainCardId: 'wateringcan',
          resolveText: '棚からブリキのじょうろを下ろした。中は空だ。'),
      Hotspot(id: 'sacks', label: '土嚢の山', emoji: '🪴', dx: 0.72, dy: 0.80,
          gainCardId: 'fertilizer',
          resolveText: '土嚢を破ると、黒く肥えた培養土が出てきた。'),
      Hotspot(id: 'barrel', label: '雨水の樽', emoji: '🛢️', dx: 0.16, dy: 0.36,
          requiredCardId: 'wateringcan', gainCardId: 'fullcan',
          resolveText: 'じょうろを樽に沈め、たっぷりと水を汲んだ。',
          lockedText: '雨水を溜めた樽。水を運ぶ入れ物がいる。'),
      Hotspot(id: 'case', label: 'ガラスの陳列箱', emoji: '🔒', dx: 0.40, dy: 0.28,
          requiredCardId: 'lockpick', gainCardId: 'skykey',
          resolveText: 'ピックで留め金を外すと、細長い真鍮の鍵が収まっていた。',
          lockedText: 'ガラスの箱に鍵が飾られている。留め金は小さな錠だ。'),
      Hotspot(id: 'trellis', label: '天窓下の格子', emoji: '🪟', dx: 0.56, dy: 0.56,
          requiredCardId: 'vine', revealIds: ['skylight'],
          resolveText: '蔓を根元に置くと、格子を伝って一気に天窓まで這い上がった。',
          lockedText: '天窓まで格子が伸びているが、掴んで登れる高さではない。'),
      Hotspot(id: 'skylight', label: '天窓', emoji: '🌙', dx: 0.52, dy: 0.16,
          hiddenInitially: true,
          requiredCardId: 'skykey', isExit: true,
          resolveText: '蔓を登って天窓の錠を開けると、夜風が一気に流れ込んだ──。',
          lockedText: '天窓には内側から錠が下りている。細い鍵穴だ。'),
    ],
  ),
];

GameCard cardById(String id) =>
    kCards.firstWhere((c) => c.id == id, orElse: () => _unknown);

const GameCard _unknown =
    GameCard(id: '?', name: '???', emoji: '❓', desc: '');

/// A+B から合成結果のカードidを返す。成立しなければ null。
Recipe? findRecipe(String a, String b) {
  for (final r in kRecipes) {
    if (r.matches(a, b)) return r;
  }
  return null;
}

/// 合成ラボで最初から卓上に並ぶ素材。合成でしか手に入らないカードと、
/// 真エンディングの記念カードは除く（＝部屋で拾える物だけ）。
List<GameCard> labMaterials() => [
      for (final c in kCards)
        if (!c.crafted && c.id != kTrueEndCardId) c,
    ];

/// レシピを順不同で一意に指す保存キー。
String recipeKey(String a, String b) =>
    a.compareTo(b) <= 0 ? '$a+$b' : '$b+$a';
