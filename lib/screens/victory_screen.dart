import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ookura_promo/ookura_promo.dart';
import 'package:ookura_review/ookura_review.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/catalog.dart';
import '../state/game_state.dart';
import '../theme.dart';
import '../widgets/card_widgets.dart';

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
                  const SizedBox(height: 14),
                  _MedalPanel(game: game),
                  const SizedBox(height: 28),
                  const Text(
                    '冷たい夜風が頬を撫でた。\nあなたは LOCKD された部屋から、自由になった。',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: LockdTheme.textDim, height: 1.6),
                  ),
                  if (game.trueEnded) ...[
                    const SizedBox(height: 24),
                    const TrueEndingPanel(),
                  ],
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

/// 部屋ごとのメダル評価。全部屋金なら真エンディングへの導入になる。
class _MedalPanel extends StatelessWidget {
  final GameState game;
  const _MedalPanel({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: LockdTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: game.trueEnded ? LockdTheme.gold : Colors.white12),
      ),
      child: Column(
        children: [
          const Text('メダル評価',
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
                  Expanded(
                    child: Text(room.name,
                        style: const TextStyle(
                            color: LockdTheme.textDim, fontSize: 12)),
                  ),
                  Text(GameState.medalEmoji(game.medalRank(room.id)),
                      style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          if (!game.trueEnded) ...[
            const SizedBox(height: 8),
            const Text(
              '全部屋をノーヒント・最短手数・好タイムの金メダルで破ると、\nもうひとつの結末が明かされる。',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: LockdTheme.textDim, fontSize: 10, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

/// 真エンディングだけを読み返す画面。全部屋金を揃えたあとなら、本編の
/// 進行状況（クリア済みかどうか）に関わらずタイトルから開ける。
class TrueEndingScreen extends StatelessWidget {
  const TrueEndingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('真エンディング', style: TextStyle(fontSize: 16)),
      ),
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: const TrueEndingPanel(),
            ),
          ),
        ),
      ),
    );
  }
}

/// 真エンディング：追加エピローグと隠しカード（黄金の懐中時計）の開放。
class TrueEndingPanel extends StatelessWidget {
  const TrueEndingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2415),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LockdTheme.gold, width: 1.5),
      ),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              colors: [LockdTheme.goldBright, LockdTheme.gold],
            ).createShader(r),
            child: const Text('真エンディング',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: Colors.white)),
          ),
          const Text('TRUE END',
              style: TextStyle(
                  color: LockdTheme.textDim,
                  letterSpacing: 4,
                  fontSize: 10)),
          const SizedBox(height: 16),
          const Text(
            'すべての部屋を、誰の助けも借りず、一手も迷わずに破ったあなたへ。\n\n'
            '扉の外の石畳に、黄金の懐中時計が落ちていた。\n'
            '拾い上げると、蓋の裏に刻まれた頭文字が月明かりに光る。\n'
            '──それは、あなた自身の頭文字だった。\n\n'
            'この部屋を LOCKD したのは、いつかの夜のあなただ。\n'
            'そして今夜、あなたは自分の仕掛けたすべての錠を破った。',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFFEDE9F2), fontSize: 12, height: 1.8),
          ),
          const SizedBox(height: 18),
          BigCard(card: cardById(kTrueEndCardId)),
          const SizedBox(height: 10),
          const Text('隠しカードが図鑑に加わった',
              style: TextStyle(color: LockdTheme.goldBright, fontSize: 11)),
        ],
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
