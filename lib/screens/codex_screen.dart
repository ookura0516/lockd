import 'package:flutter/material.dart';
import 'package:ookura_promo/ookura_promo.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../state/game_state.dart';
import '../theme.dart';
import '../widgets/card_widgets.dart';

/// カード図鑑。これまでに一度でも入手・合成したカードを恒久的に記録する。
/// 隠しレシピの成果物は「隠しレシピ」、真エンディング限定カードは
/// 「全部屋で金メダル」として存在だけを予告し、全カード発見を周回の目標にする。
class CodexScreen extends StatelessWidget {
  const CodexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final found = game.lifetimeDiscovered;
    final total = kCards.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('カード図鑑  ${found.length}/$total'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: LockdTheme.roomGradient,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: kCards.length,
                  itemBuilder: (context, i) {
                    final card = kCards[i];
                    if (found.contains(card.id)) {
                      return CardTile(
                        card: card,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => Dialog(
                            backgroundColor: Colors.transparent,
                            child: BigCard(card: card),
                          ),
                        ),
                      );
                    }
                    if (card.id == kTrueEndCardId) {
                      // 真エンディング（全部屋・金メダル）でのみ開放される枠。
                      return const _UnknownTile(
                          emoji: '🥇', label: '全部屋で金メダル');
                    }
                    if (kHiddenCardIds.contains(card.id)) {
                      return const _UnknownTile(
                          emoji: '❓', label: '隠しレシピ');
                    }
                    return const _UnknownTile(emoji: '🔒', label: '？？？');
                  },
                ),
              ),
              if (found.length < total)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '「隠しレシピ」は本編の攻略に不要な、手持ちカードの意外な組み合わせ。'
                    '🥇の枠は、全部屋を金メダルで破ったときに開く。',
                    style:
                        TextStyle(color: LockdTheme.textDim, fontSize: 11),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: PromoBanner(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnknownTile extends StatelessWidget {
  final String emoji;
  final String label;
  const _UnknownTile({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: LockdTheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji,
              style: TextStyle(
                  fontSize: 30,
                  color: Colors.white.withValues(alpha: 0.35))),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: LockdTheme.textDim),
          ),
        ],
      ),
    );
  }
}
