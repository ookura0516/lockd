import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../state/game_state.dart';
import '../theme.dart';
import 'codex_screen.dart';
import 'room_screen.dart';
import 'victory_screen.dart';

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    return Scaffold(
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔒', style: TextStyle(fontSize: 76)),
                  const SizedBox(height: 12),
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      colors: [LockdTheme.goldBright, LockdTheme.gold],
                    ).createShader(r),
                    child: const Text(
                      'LOCKD',
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Text(
                    'T H E   R O O M',
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 6,
                      color: LockdTheme.textDim,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'カードを組み合わせ、部屋の謎を解いて脱出せよ。',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: LockdTheme.textDim, fontSize: 13),
                  ),
                  const SizedBox(height: 40),
                  if (!game.loaded)
                    const CircularProgressIndicator(color: LockdTheme.gold)
                  else ...[
                    if (game.finished) ...[
                      _BigButton(
                        label: '🏆 結果を見る',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const VictoryScreen()),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _BigButton(
                        label: 'はじめから',
                        outlined: true,
                        onTap: () => _restart(context),
                      ),
                    ] else if (game.hasSave) ...[
                      _BigButton(
                        label: 'つづきから',
                        onTap: () => _enter(context),
                      ),
                      const SizedBox(height: 14),
                      _BigButton(
                        label: 'はじめから',
                        outlined: true,
                        onTap: () => _restart(context),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '現在地：${game.room.name}',
                        style: const TextStyle(
                            color: LockdTheme.textDim, fontSize: 12),
                      ),
                    ] else
                      _BigButton(
                        label: '脱出を始める',
                        onTap: () => _enter(context),
                      ),
                    if (game.lifetimeDiscovered.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _BigButton(
                        label:
                            '📖 カード図鑑  ${game.lifetimeDiscovered.length}/${kCards.length}',
                        outlined: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const CodexScreen()),
                        ),
                      ),
                    ],
                    if (game.bestMedals.isNotEmpty ||
                        game.bestTimes.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _MedalBoard(game: game),
                    ],
                  ],
                  const SizedBox(height: 48),
                  const Text(
                    'すべてオフラインで完結・データは端末内のみ',
                    style: TextStyle(color: Color(0xFF5D5870), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _enter(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoomScreen()),
    );
  }

  Future<void> _restart(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('はじめからやり直す？'),
        content: const Text('これまでの進行はすべて消えます。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('やめる')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('やり直す')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<GameState>().reset();
      if (context.mounted) _enter(context);
    }
  }
}

/// 部屋ごとのメダルとベストタイムの一覧。全部屋金で真エンディングを予告する。
class _MedalBoard extends StatelessWidget {
  final GameState game;
  const _MedalBoard({required this.game});

  static String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: LockdTheme.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: game.trueEnded ? LockdTheme.gold : Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('🏅 部屋の記録',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: LockdTheme.goldBright,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 10),
          for (final room in kRooms)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                        GameState.medalEmoji(game.medalRank(room.id)),
                        style: const TextStyle(fontSize: 15)),
                  ),
                  Expanded(
                    child: Text(room.name,
                        style: const TextStyle(
                            color: Color(0xFFEDE9F2), fontSize: 12)),
                  ),
                  Text(
                    game.bestTimes.containsKey(room.id)
                        ? _formatTime(game.bestTimes[room.id]!)
                        : '--:--',
                    style: const TextStyle(
                        color: LockdTheme.textDim, fontSize: 12),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            game.trueEnded
                ? '⌚ 真エンディング達成'
                : '金メダル＝ノーヒント・最短手数・好タイム。\n全部屋で金を獲ると──？',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: game.trueEnded
                    ? LockdTheme.goldBright
                    : LockdTheme.textDim,
                fontSize: 10,
                height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool outlined;
  const _BigButton(
      {required this.label, required this.onTap, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 54,
      child: outlined
          ? OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: LockdTheme.gold,
                side: const BorderSide(color: LockdTheme.gold),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(label, style: const TextStyle(fontSize: 16)),
            )
          : FilledButton(
              onPressed: onTap,
              child: Text(label, style: const TextStyle(fontSize: 17)),
            ),
    );
  }
}
