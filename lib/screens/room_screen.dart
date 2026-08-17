import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ookura_review/ookura_review.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../models.dart';
import '../state/game_state.dart';
import '../theme.dart';
import '../widgets/card_widgets.dart';
import 'combine_screen.dart';
import 'victory_screen.dart';

class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> with WidgetsBindingObserver {
  bool _introShown = false;

  // クリアタイム計測。操作の直前・画面離脱・バックグラウンド移行のたびに
  // 前回フラッシュ以降の秒数を GameState.addElapsed へ積む。
  final Stopwatch _watch = Stopwatch();
  int _flushedSeconds = 0;
  late GameState _game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _watch.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowIntro());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game = context.read<GameState>();
  }

  @override
  void dispose() {
    _flushElapsed();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // バックグラウンド中は計時を止める（放置でタイムが伸びないように）。
    if (state == AppLifecycleState.resumed) {
      _watch.start();
    } else {
      _flushElapsed();
      _watch.stop();
    }
  }

  void _flushElapsed() {
    final total = _watch.elapsed.inSeconds;
    final delta = total - _flushedSeconds;
    if (delta > 0) {
      _flushedSeconds = total;
      _game.addElapsed(delta);
    }
  }

  void _maybeShowIntro() {
    if (_introShown) return;
    _introShown = true;
    final game = context.read<GameState>();
    _showRoomIntro(game.room);
  }

  Future<void> _showRoomIntro(GameRoom room) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Column(
          children: [
            Text(room.name,
                style: const TextStyle(
                    color: LockdTheme.goldBright, fontWeight: FontWeight.bold)),
            Text(room.subtitle,
                style: const TextStyle(
                    color: LockdTheme.textDim, fontSize: 11, letterSpacing: 2)),
          ],
        ),
        content: Text(room.intro, style: const TextStyle(height: 1.5)),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('調べはじめる')),
        ],
      ),
    );
  }

  Future<void> _onTapHotspot(Hotspot h) async {
    final game = context.read<GameState>();
    if (game.isResolved(h.id)) {
      _toast(h.resolveText.isEmpty ? 'もう調べ終えた。' : h.resolveText);
      return;
    }
    // 錠で、まだ必要カードを持っていない → 持ち物を使うか選ばせる
    if (h.isLock && !game.has(h.requiredCardId!)) {
      await _showLockedDialog(h);
      return;
    }
    _flushElapsed();
    final result = game.tap(h);
    HapticFeedback.lightImpact();
    await _handleResult(result, h);
  }

  Future<void> _showLockedDialog(Hotspot h) async {
    final use = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${h.emoji} ${h.label}'),
        content: Text(h.lockedText, style: const TextStyle(height: 1.4)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('閉じる')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('持ち物を使う')),
        ],
      ),
    );
    if (use == true && mounted) {
      await _pickCardToUse(h);
    }
  }

  Future<void> _pickCardToUse(Hotspot h) async {
    final game = context.read<GameState>();
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: LockdTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _DeckPicker(deck: game.deck, prompt: 'どのカードを使う？'),
    );
    if (picked == null || !mounted) return;
    _flushElapsed();
    final result = game.useCardOn(h, picked);
    HapticFeedback.lightImpact();
    await _handleResult(result, h);
  }

  Future<void> _handleResult(ActionResult r, Hotspot h) async {
    switch (r.outcome) {
      case ActionOutcome.gained:
      case ActionOutcome.unlocked:
        if (r.card != null) {
          await _showGainDialog(r.message, r.card!);
        } else {
          await _showMessageDialog(h.label, r.message);
        }
        break;
      case ActionOutcome.advanced:
        // 部屋を1つ抜けた＝満足度が高い瞬間。依頼の資格だけ積む。
        await ReviewModule.instance.signal();
        await _showTransition(r.message);
        if (mounted) {
          setState(() {}); // 新しい部屋を描画
          _showRoomIntro(context.read<GameState>().room);
        }
        break;
      case ActionOutcome.escaped:
        await _showTransition(r.message);
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const VictoryScreen()),
          );
        }
        break;
      case ActionOutcome.nothing:
      case ActionOutcome.alreadyHave:
        _toast(r.message);
        break;
    }
  }

  Future<void> _showGainDialog(String message, GameCard card) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.4)),
            const SizedBox(height: 18),
            BigCard(card: card),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('受け取る')),
        ],
      ),
    );
  }

  Future<void> _showMessageDialog(String title, String message) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message, style: const TextStyle(height: 1.4)),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _showTransition(String message) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        backgroundColor: LockdTheme.surface,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🚪', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.5)),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('進む')),
        ],
      ),
    );
  }

  Future<void> _showHint() async {
    final game = context.read<GameState>();
    await showModalBottomSheet(
      context: context,
      backgroundColor: LockdTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final shown = game.room.hints.take(game.hintLevel).toList();
          final hasMore = game.hintLevel < game.room.hints.length;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('💡 ヒント',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: LockdTheme.goldBright)),
                const SizedBox(height: 16),
                if (shown.isEmpty)
                  const Text('行き詰まったら、少しずつヒントを開けます。',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: LockdTheme.textDim)),
                for (var i = 0; i < shown.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ',
                            style: const TextStyle(color: LockdTheme.gold)),
                        Expanded(
                            child: Text(shown[i],
                                style: const TextStyle(height: 1.4))),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                if (hasMore)
                  FilledButton(
                    onPressed: () {
                      game.nextHint();
                      setSheet(() {});
                    },
                    child: Text(game.hintLevel == 0
                        ? 'ヒントを見る'
                        : '次のヒントを見る'),
                  )
                else if (shown.isNotEmpty)
                  const Text('これ以上のヒントはありません。',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: LockdTheme.textDim, fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final room = game.room;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(room.name, style: const TextStyle(fontSize: 16)),
            Text('${room.subtitle}  ·  Act ${game.roomIndex + 1}/${kRooms.length}',
                style: const TextStyle(
                    fontSize: 10, color: LockdTheme.textDim, letterSpacing: 1)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Text('💡', style: TextStyle(fontSize: 20)),
            tooltip: 'ヒント',
            onPressed: _showHint,
          ),
        ],
      ),
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    return Stack(
                      children: [
                        for (final h in game.visibleHotspots)
                          Positioned(
                            left: h.dx * c.maxWidth - 38,
                            top: h.dy * c.maxHeight - 38,
                            child: _HotspotView(
                              hotspot: h,
                              resolved: game.isResolved(h.id),
                              onTap: () => _onTapHotspot(h),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              _DeckBar(
                count: game.deck.length,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CombineScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotspotView extends StatelessWidget {
  final Hotspot hotspot;
  final bool resolved;
  final VoidCallback onTap;
  const _HotspotView(
      {required this.hotspot, required this.resolved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLock = hotspot.isLock;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: resolved
                  ? Colors.black26
                  : (isLock
                      ? LockdTheme.surfaceHi
                      : LockdTheme.surface.withValues(alpha: 0.9)),
              shape: BoxShape.circle,
              border: Border.all(
                color: resolved
                    ? Colors.white12
                    : (isLock ? LockdTheme.gold : Colors.white24),
                width: isLock && !resolved ? 2 : 1,
              ),
              boxShadow: resolved
                  ? null
                  : [
                      BoxShadow(
                        color: (isLock ? LockdTheme.gold : Colors.white)
                            .withValues(alpha: 0.18),
                        blurRadius: 16,
                      )
                    ],
            ),
            child: Opacity(
              opacity: resolved ? 0.45 : 1,
              child: Text(hotspot.emoji, style: const TextStyle(fontSize: 34)),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              resolved ? '✓ ${hotspot.label}' : hotspot.label,
              style: TextStyle(
                fontSize: 11,
                color: resolved ? LockdTheme.textDim : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckBar extends StatelessWidget {
  final int count;
  final VoidCallback onOpen;
  const _DeckBar({required this.count, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        height: 56,
        child: FilledButton.icon(
          onPressed: onOpen,
          icon: const Text('🎒', style: TextStyle(fontSize: 22)),
          label: Text('デッキ・合成  ($count枚)',
              style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}

/// 錠にカードを使うときの簡易ピッカー（ボトムシート）。
class _DeckPicker extends StatelessWidget {
  final List deck;
  final String prompt;
  const _DeckPicker({required this.deck, required this.prompt});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(prompt,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final c in deck)
                CardTile(
                    card: c,
                    onTap: () => Navigator.pop(context, c.id)),
            ],
          ),
        ],
      ),
    );
  }
}
