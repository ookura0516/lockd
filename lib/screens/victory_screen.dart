import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ookura_promo/ookura_promo.dart';
import 'package:ookura_review/ookura_review.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/catalog.dart';
import '../state/game_state.dart';
import '../theme.dart';

class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key});

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen> {
  /// 勝利演出とOSダイアログが重ならないよう待つためのタイマー。画面を離れたら
  /// 止める（放置すると State を掴んだまま残る）。
  Timer? _reviewTimer;

  @override
  void initState() {
    super.initState();
    // 全部屋クリア直後＝満足度のピーク。頻度・年間上限は ReviewRules 側。
    ReviewModule.instance.signal();
    _reviewTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) ReviewModule.instance.maybeRequest();
    });
  }

  @override
  void dispose() {
    _reviewTimer?.cancel();
    super.dispose();
  }

  // Format elapsed seconds as mm:ss for display and share text.
  static String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // Build a spoiler-free clear-proof message with auto hashtags.
  // ストアリンクを末尾に付けて、拡散を流入に変換する（設計 §5.1）。
  static Future<String> _buildShareText(GameState game) async {
    final body = '🗝️ LOCKD: THE ROOM 脱出成功！\n'
        '集めたカード: ${game.discovered.length} 枚\n'
        '操作回数: ${game.moves} 手\n'
        'クリアタイム: ${_formatTime(game.elapsedSeconds)}\n'
        '突破した部屋: ${kRooms.length} / ${kRooms.length}\n'
        'あなたは LOCKD された部屋から自由になれるか？\n'
        '#LOCKDTHEROOM #脱出ゲーム #謎解き #デッキ構築';
    return withStoreLink(body, campaign: 'share_victory');
  }

  Future<void> _share(BuildContext context, GameState game) async {
    final box = context.findRenderObject() as RenderBox?;
    final text = await _buildShareText(game);
    // sharePositionOrigin is required for iPad popover anchoring.
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'LOCKD: THE ROOM 脱出成功！',
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [Color(0xFF3A3320), Color(0xFF15131C), Color(0xFF0C0A12)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🗝️', style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 16),
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      colors: [LockdTheme.goldBright, LockdTheme.gold],
                    ).createShader(r),
                    child: const Text('脱出成功',
                        style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            color: Colors.white)),
                  ),
                  const SizedBox(height: 8),
                  const Text('YOU ESCAPED',
                      style: TextStyle(
                          color: LockdTheme.textDim,
                          letterSpacing: 4,
                          fontSize: 12)),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: LockdTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        _Stat(label: '集めたカード', value: '${game.discovered.length} 枚'),
                        const SizedBox(height: 10),
                        _Stat(label: '操作回数', value: '${game.moves} 手'),
                        const SizedBox(height: 10),
                        _Stat(
                            label: 'クリアタイム',
                            value: _formatTime(game.elapsedSeconds)),
                        const SizedBox(height: 10),
                        _Stat(label: '突破した部屋',
                            value: '${kRooms.length} / ${kRooms.length}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    '冷たい夜風が頬を撫でた。\nあなたは LOCKD された部屋から、自由になった。',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: LockdTheme.textDim, height: 1.6),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 240,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _share(context, game),
                      icon: const Icon(Icons.share, size: 20),
                      label: const Text('結果をシェア',
                          style: TextStyle(fontSize: 16)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LockdTheme.goldBright,
                        side: const BorderSide(color: LockdTheme.gold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 240,
                    height: 52,
                    child: FilledButton(
                      onPressed: () async {
                        await context.read<GameState>().reset();
                        if (context.mounted) {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        }
                      },
                      child: const Text('もう一度挑戦する',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Text('タイトルへ',
                        style: TextStyle(color: LockdTheme.textDim)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: LockdTheme.textDim)),
        const SizedBox(width: 24),
        Text(value,
            style: const TextStyle(
                color: LockdTheme.goldBright,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
      ],
    );
  }
}
