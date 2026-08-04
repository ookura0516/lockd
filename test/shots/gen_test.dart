// Soft-render Google Play screenshots for LOCKD: THE ROOM without a simulator.
//
// Renders the REAL app screens (title / room / combine / victory) into
// 1242x2688 PNGs with proper Japanese text + emoji. State is seeded directly
// via public GameState fields (no SharedPreferences / plugins involved).
//
// Run: flutter test test/shots/gen_test.dart  -> PNGs land in test/shots/out/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:lockd/screens/title_screen.dart';
import 'package:lockd/screens/room_screen.dart';
import 'package:lockd/screens/combine_screen.dart';
import 'package:lockd/screens/victory_screen.dart';
import 'package:lockd/state/game_state.dart';
import 'package:lockd/theme.dart';

/// GameState whose `load()` is a no-op (no SharedPreferences) and which reports
/// as loaded immediately, so the title screen shows its buttons.
class _SeedGameState extends GameState {
  @override
  bool get loaded => true;

  @override
  Future<void> load() async {}
}

/// A mid-game seed: partway through Act 1 with a handful of cards, including a
/// crafted one, so the deck bar / combine grid look populated.
_SeedGameState _midGame() {
  final g = _SeedGameState();
  g.roomIndex = 0; // 独房 (cell)
  g.discovered
    ..add('wire')
    ..add('stick')
    ..add('rag')
    ..add('flint')
    ..add('oil')
    ..add('lockpick')
    ..add('oilyrag');
  g.resolved
    ..add('cell/bed')
    ..add('cell/corner');
  g.moves = 6;
  g.elapsedSeconds = 372;
  return g;
}

/// A finished game for the victory screen.
_SeedGameState _finished() {
  final g = _SeedGameState();
  g.roomIndex = 2;
  g.finished = true;
  g.discovered.addAll(const [
    'wire', 'stick', 'rag', 'flint', 'lockpick', 'oil', 'oilyrag',
    'torch_unlit', 'torch', 'key1', 'string', 'magnet', 'magnetline',
    'safekey', 'bluebook', 'redbook', 'code', 'key2', 'gear', 'handle',
    'crank', 'rope', 'hook', 'grapnel',
  ]);
  g.moves = 41;
  g.elapsedSeconds = 928;
  return g;
}

const _fallback = ['AppleEmoji'];

Future<void> _capture(
  WidgetTester tester,
  Widget screen,
  GameState game,
  String name, {
  bool dismissDialog = false,
}) async {
  final key = GlobalKey();
  tester.view.physicalSize = const Size(414, 896);
  tester.view.devicePixelRatio = 1.0;

  final base = LockdTheme.dark;
  const labelStyle = TextStyle(
      fontFamily: 'JP',
      fontFamilyFallback: _fallback,
      fontWeight: FontWeight.bold);
  final themed = base.copyWith(
    textTheme:
        base.textTheme.apply(fontFamily: 'JP', fontFamilyFallback: _fallback),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(labelStyle),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(textStyle: labelStyle),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: labelStyle),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle:
          const TextStyle(fontFamily: 'JP', fontFamilyFallback: _fallback),
    ),
  );

  try {
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ChangeNotifierProvider<GameState>.value(
          value: game,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: themed,
            home: DefaultTextStyle(
              style: const TextStyle(
                  fontFamily: 'JP', fontFamilyFallback: _fallback),
              child: screen,
            ),
          ),
        ),
      ),
    );
  } catch (_) {/* initState plugin exceptions swallowed */}

  // Bounded pumps (some screens keep animations / post-frame dialogs alive).
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 300));

  // Some screens open an intro dialog in a post-frame callback. For the clean
  // gameplay shot, dismiss it by tapping its confirm button, then re-pump.
  if (dismissDialog) {
    try {
      final btn = find.text('調べはじめる');
      if (btn.evaluate().isNotEmpty) {
        await tester.tap(btn);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 300));
      }
    } catch (_) {}
  }
  tester.takeException();

  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  late final Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = png!.buffer.asUint8List();
    image.dispose();
  });
  final dir = Directory('test/shots/out')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
}

void main() {
  setUpAll(() async {
    const fonts = {
      'JP': 'test/shots/jp.ttc',
      'MaterialIcons': 'test/shots/micons.otf',
      'AppleEmoji': '/System/Library/Fonts/Apple Color Emoji.ttc',
    };
    for (final fam in fonts.entries) {
      final f = File(fam.value);
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync();
      await (FontLoader(fam.key)
            ..addFont(Future.value(ByteData.view(bytes.buffer))))
          .load();
    }
  });

  testWidgets('01 title', (t) async {
    await _capture(t, const TitleScreen(), _midGame(), '01_title');
  });

  testWidgets('02 room', (t) async {
    await _capture(t, const RoomScreen(), _midGame(), '02_room',
        dismissDialog: true);
  });

  testWidgets('03 combine', (t) async {
    await _capture(t, const CombineScreen(), _midGame(), '03_combine');
  });

  testWidgets('04 victory', (t) async {
    await _capture(t, const VictoryScreen(), _finished(), '04_victory');
  });
}
