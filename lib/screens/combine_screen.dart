import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../models.dart';
import '../state/game_state.dart';
import '../theme.dart';
import '../widgets/card_widgets.dart';

class CombineScreen extends StatefulWidget {
  const CombineScreen({super.key});

  @override
  State<CombineScreen> createState() => _CombineScreenState();
}

class _CombineScreenState extends State<CombineScreen> {
  String? _a;
  String? _b;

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
        // 2枚埋まっていたら古い方を入れ替え
        _a = _b;
        _b = id;
      }
    });
  }

  Future<void> _combine() async {
    if (_a == null || _b == null) return;
    final game = context.read<GameState>();
    final result = game.combine(_a!, _b!);
    if (result.outcome == ActionOutcome.gained) {
      HapticFeedback.mediumImpact();
      await _showSuccess(result);
      setState(() {
        _a = null;
        _b = null;
      });
    } else if (result.outcome == ActionOutcome.alreadyHave) {
      _toast(result.message);
    } else {
      HapticFeedback.heavyImpact();
      _toast(result.message);
      setState(() => _b = null);
    }
  }

  Future<void> _showSuccess(ActionResult r) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        title: const Text('⚒  合成成功！',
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
              onPressed: () => Navigator.pop(ctx),
              child: const Text('受け取る')),
        ],
      ),
    );
  }

  void _showDetail(GameCard c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Text(c.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 8),
          Expanded(child: Text(c.name)),
        ]),
        content: Text(c.desc, style: const TextStyle(height: 1.4)),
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

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final deck = game.deck;
    final canCombine = _a != null && _b != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('デッキ・合成', style: TextStyle(fontSize: 16)),
      ),
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Column(
            children: [
              _CombineBar(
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
                  child: Text('持ち物（タップで選択 / 長押しで詳細）',
                      style: TextStyle(
                          color: LockdTheme.textDim, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: deck.isEmpty
                    ? const Center(
                        child: Text('まだ何も持っていない。\n部屋を調べてカードを集めよう。',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: LockdTheme.textDim)))
                    : GridView.count(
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

class _CombineBar extends StatelessWidget {
  final GameCard? a;
  final GameCard? b;
  final bool canCombine;
  final VoidCallback onCombine;
  final VoidCallback onClear;
  const _CombineBar({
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('＋',
                    style: TextStyle(
                        fontSize: 26,
                        color: LockdTheme.gold,
                        fontWeight: FontWeight.bold)),
              ),
              _Slot(card: b),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('＝',
                    style: TextStyle(
                        fontSize: 26,
                        color: LockdTheme.gold,
                        fontWeight: FontWeight.bold)),
              ),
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
                  child: const Text('合成する', style: TextStyle(fontSize: 16)),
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
        border: Border.all(
            color: card == null ? Colors.white12 : LockdTheme.gold),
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
