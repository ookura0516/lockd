# 🔒 LOCKD: THE ROOM

**リアル脱出ゲーム × デッキ構築** — カードを組み合わせ（A＋B＝C）、部屋の謎を解いて脱出するパズルゲーム。

Flutter製。完全オフライン・サーバー無し・データは端末内のみ（`shared_preferences`）。

## 遊び方

1. 部屋のあちこちを **調べて** アイテムカードを集める
2. 「🎒 デッキ・合成」で **2枚のカードを組み合わせ**、新しい道具を作る（例：針金 ＋ 木の棒 ＝ 開錠ピック）
3. 作った道具を **錠や仕掛けに使う** と、新たな手がかりや次の部屋が開く
4. 全3部屋（独房 → 書斎 → 時計塔）を突破して **脱出！**

行き詰まったら 💡 ヒント を段階的に開けます。

## 合成（synthesis）エンジン

各カードにプロパティタグを持たせ、明示的なレシピ表（`A + B = C`、順不同）で合成を駆動する **独自設計**。既存ボードゲームのカードルール体系には依存していません。コンテンツはデータ駆動（`lib/data/catalog.dart`）で、カード・レシピ・部屋を追記するだけで拡張できます。

## 構成

| 層 | ファイル |
|---|---|
| モデル | `lib/models.dart` |
| コンテンツ | `lib/data/catalog.dart`（カード25・レシピ8・部屋3） |
| 状態管理 | `lib/state/game_state.dart`（provider / 永続化） |
| 画面 | `lib/screens/`（タイトル・部屋・合成・脱出） |

## 開発

```bash
flutter pub get
flutter test            # ロジック / ソルバビリティ 13件
flutter analyze
flutter run
```

### リリースビルド

```bash
flutter build apk --release        # APK
flutter build appbundle --release  # AAB（Play Store 用）
```

Android のリリース署名は `android/key.properties` と `android/app/lockd-release.jks` を使用します（リポジトリには含めません）。

## プライバシー

[PRIVACY.md](PRIVACY.md) を参照。個人情報・利用データの収集や外部送信は一切ありません。

## ライセンス

© 2026 ookura. All rights reserved.
