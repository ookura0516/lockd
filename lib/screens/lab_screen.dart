import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../models.dart';
import '../state/game_state.dart';
import '../theme.dart';
import '../widgets/card_widgets.dart';

/// 合成ラボ — 脱出後に開く「答え合わせのいらない卓」。
///
/// 部屋で拾える素材を最初から全部並べ、自由に2枚を組み合わせて
/// レシピを探す。本編の進行（所持カード・手数・部屋）には一切触れず、
/// 触るのは図鑑（lifetimeDiscovered）と発見済みレシピだけ。
class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  String? _a;
  String? _b;

  @override
  void initState() {
    super.initState();
    // 本編で作ったことのある合成は、ラボでも発見済みとして扱う。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<GameState>().seedLabRecipes();
    });
  }

  void _select(String id) {
    setState(() {
      if (_a == id) {
        _a = null;
        return;
      }
      if (_b == id) {
        _b = null;
        return;
      }
      if (_a == null) {
        _a = id;
      } else if (_b == null) {
        _b = id;
      } else {
        _a = _b;
        _b = id;
      }
    });
  }

  Future<void> _combine() async {
    if (_a == null || _b == null) return;
    final game = context.read<GameState>();
    final result = game.labCombine(_a!, _b!);
    switch (result.outcome) {
      case ActionOutcome.gained:
        HapticFeedback.mediumImpact();
        await _showSuccess(result);
        if (!mounted) return;
        setState(() {
          _a = null;
          _b = null;
        });
      case ActionOutcome.alreadyHave:
        HapticFeedback.selectionClick();
        _toast(result.message);
        setState(() {
          _a = null;
          _b = null;
        });
      default:
        HapticFeedback.heavyImpact();
        _toast(result.message);
        setState(() => _b = null);
    }
  }

  Future<void> _showSuccess(ActionResult r) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        title: const Text('🧪  新しいレシピ！',
            textAlign: TextAlign.center,
            style: TextStyle(color: LockdTheme.goldBright)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r.message,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.4)),
            const SizedBox(height: 18),
            if (r.card != null) BigCard(card: r.card!),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('控える')),
        ],
      ),
    );
  }

  void _showDetail(GameCard c) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Text(c.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 8),
          Expanded(child: Text(c.name)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.desc, style: const TextStyle(height: 1.4)),
            if (c.tags.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in c.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: LockdTheme.gold),
                      ),
                      child: Text(t,
                          style: const TextStyle(
                              fontSize: 11, color: LockdTheme.gold)),
                    ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('閉じる')),
        ],
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  void _openRecipeBook(GameState game) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LockdTheme.surface,
      isScrollControlled: true,
      builder: (ctx) {
        final found = <Recipe>[];
        for (final r in kRecipes) {
          if (game.discoveredRecipes.contains(recipeKey(r.inputA, r.inputB))) {
            found.add(r);
          }
        }
        final remaining = kRecipes.length - found.length;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.75),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                Text('📜 レシピ帳  ${found.length}/${kRecipes.length}',
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: LockdTheme.goldBright)),
                const SizedBox(height: 14),
                for (final r in found)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${cardById(r.inputA).emoji} ${cardById(r.inputA).name}'
                            '  ＋  '
                            '${cardById(r.inputB).emoji} ${cardById(r.inputB).name}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const Text('  →  ',
                            style: TextStyle(color: LockdTheme.gold)),
                        Expanded(
                          child: Text(
                            '${cardById(r.output).emoji} ${cardById(r.output).name}',
                            style: const TextStyle(
                                fontSize: 12, color: LockdTheme.goldBright),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (remaining > 0) ...[
                  const Divider(height: 28, color: Colors.white12),
                  Text('未発見のレシピが $remaining 件ある。\n'
                      'カードの詳細（長押し）に出るタグが手がかりになる。',
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: LockdTheme.textDim)),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: Text('すべてのレシピを見つけた。この卓に、もう秘密はない。',
                        style: TextStyle(
                            fontSize: 12, color: LockdTheme.goldBright)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final deck = game.labDeck;
    final found = game.labFoundCount;
    final canCombine = _a != null && _b != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧪 合成ラボ', style: TextStyle(fontSize: 16)),
        actions: [
          TextButton.icon(
            onPressed: () => _openRecipeBook(game),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: Text('$found/${kRecipes.length}'),
            style: TextButton.styleFrom(foregroundColor: LockdTheme.gold),
          ),
        ],
      ),
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Column(
            children: [
              _LabBar(
                a: _a == null ? null : cardById(_a!),
                b: _b == null ? null : cardById(_b!),
                canCombine: canCombine,
                onCombine: _combine,
                onClear: () => setState(() {
                  _a = null;
                  _b = null;
                }),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('卓の上（タップで選択 / 長押しでタグを見る）',
                      style:
                          TextStyle(color: LockdTheme.textDim, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: GridView.count(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                  children: [
                    for (final c in deck)
                      GestureDetector(
                        onLongPress: () => _showDetail(c),
                        child: CardTile(
                          card: c,
                          selected: c.id == _a || c.id == _b,
                          onTap: () => _select(c.id),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabBar extends StatelessWidget {
  final GameCard? a;
  final GameCard? b;
  final bool canCombine;
  final VoidCallback onCombine;
  final VoidCallback onClear;
  const _LabBar({
    required this.a,
    required this.b,
    required this.canCombine,
    required this.onCombine,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Slot(card: a),
              const _Sign('＋'),
              _Slot(card: b),
              const _Sign('＝'),
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Text('❓', style: TextStyle(fontSize: 28)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: canCombine ? onCombine : null,
                  child: const Text('試してみる', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: (a != null || b != null) ? onClear : null,
                icon: const Icon(Icons.refresh),
                color: LockdTheme.textDim,
                tooltip: '選択をクリア',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Sign extends StatelessWidget {
  final String label;
  const _Sign(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Text(label,
          style: const TextStyle(
              fontSize: 26,
              color: LockdTheme.gold,
              fontWeight: FontWeight.bold)),
    );
  }
}

class _Slot extends StatelessWidget {
  final GameCard? card;
  const _Slot({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: card == null ? Colors.black26 : LockdTheme.surfaceHi,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: card == null ? Colors.white12 : LockdTheme.gold),
      ),
      child: card == null
          ? const Text('?',
              style: TextStyle(color: LockdTheme.textDim, fontSize: 22))
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(card!.emoji, style: const TextStyle(fontSize: 26)),
                Text(card!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 8)),
              ],
            ),
    );
  }
}
