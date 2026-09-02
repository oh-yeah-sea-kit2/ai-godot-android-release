# AIと作る Godot 4: 作ったゲームをスマホに入れる — サンプルプロジェクト『星灯りの書斎』

Kindle 本『AIと作る Godot 4: 作ったゲームをスマホに入れる』（著: OYSK2、シリーズ「AIと作る」第3巻）の特典リポジトリです。
縦画面（540x960）の1部屋脱出ゲームを、Android 向けに書き出して Google Play の内部テストで配るまでの設定をそのまま置いています。

## ダウンロード（Releases）
| ファイル | 中身 | 使う章 |
| --- | --- | --- |
| `star-lamp-study.zip` | 完成プロジェクト（アイコン・Android プリセット・書き出しスクリプト・ストア文面を含む） | 第1章〜 |

Releases: https://github.com/oh-yeah-sea-kit2/ai-godot-android-release/releases

## 開き方
1. ZIP を解凍し、`project.godot` が直下にあるフォルダを Godot 4（4.6.3 以降）のプロジェクトマネージャーで「インポート」
2. F5 で実行。縦画面のタイトル（はじめから／つづきから／遊び方／音ON）が出れば OK

## 動作確認済み（2026年9月）
- Godot 4.7.2 で作成。4.6.3 でも `--import` と `tools/smoke_test.gd` の通過を確認
- Android: debug APK を Android Emulator（API 36）で確認。release AAB は Gradle ビルドで書き出し可
- 書き出し後に背景が消える不具合（`Image.load` は書き出し後に使えない）は `load()` に直してあります（本書第5章）

## 含まれないもの
- release 用の keystore とパスワード（各自で作ります。本書第6章）
- Gradle ビルドテンプレート `android/build/`（エディタの「Android ビルドテンプレートの管理」で導入します）

## 詰まったら
[Issues](https://github.com/oh-yeah-sea-kit2/ai-godot-android-release/issues) に「詰まった」テンプレートで、Godot の版・プリセット・端末・`adb logcat | grep godot` の文言を書いてください。

## ライセンス
MIT（`LICENSE`）。背景・アイテムの画像は著者が生成AIで作成した素材で、本プロジェクトの範囲で自由に使えます。
