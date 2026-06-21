import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

/// デッキやピッカーで使う、正方形のカードタイル。
class CardTile extends StatelessWidget {
  final GameCard card;
  final bool selected;
  final bool dimmed;
  final VoidCallback? onTap;

  const CardTile({
    super.key,
    required this.card,
    this.selected = false,
    this.dimmed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: card.crafted ? LockdTheme.surfaceHi : LockdTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? LockdTheme.goldBright : Colors.white12,
            width: selected ? 2.4 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: LockdTheme.gold.withValues(alpha: 0.4), blurRadius: 14)]
              : null,
        ),
        child: Opacity(
          opacity: dimmed ? 0.4 : 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (card.crafted)
                const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 6, top: 4),
                    child: Text('⚒', style: TextStyle(fontSize: 11)),
                  ),
                )
              else
                const SizedBox(height: 16),
              Text(card.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  card.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFFEDE9F2), height: 1.1),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// 入手時などに大きく見せるカード。
class BigCard extends StatelessWidget {
  final GameCard card;
  const BigCard({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [LockdTheme.surfaceHi, LockdTheme.surface],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LockdTheme.gold, width: 1.5),
        boxShadow: [
          BoxShadow(color: LockdTheme.gold.withValues(alpha: 0.35), blurRadius: 22),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(card.emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 8),
          Text(card.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: LockdTheme.goldBright)),
          const SizedBox(height: 8),
          Text(card.desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12, color: LockdTheme.textDim, height: 1.3)),
        ],
      ),
    );
  }
}
