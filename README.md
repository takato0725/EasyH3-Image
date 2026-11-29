# EasyH3 Image

**MiniMax H3 Image を、ダブルクリックだけで使えるようにする Windows 向けツールです。**

ComfyUI（ポータブル版）とモデルを自動でダウンロードし、日本語の説明付きワークフローを用意します。
ComfyUI を触ったことがない方でも、プロンプトを書いて「実行」を押すだけで画像を作れます。

> **Powered by MiniMax-H3-Image**

---

## ⚠ 利用できない地域

MiniMax H3 Image のライセンスにより、**EU・イギリス・韓国・アメリカ**では利用できません。

---

## できること

- ダブルクリックで ComfyUI とモデル（約40GB）を自動インストール
- 動作確認済みのバージョンの ComfyUI に固定してインストール
- 2種類のワークフロー
  - **EasyH3_Image（標準）**：肌のザラつきをおさえたバランス型（LCM サンプラー）
  - **EasyH3_Image_リアル**：毛穴やテカリまで出るリアル寄り（euler サンプラー）
- 専用ポート（8190）で起動するので、ほかの ComfyUI と混ざりません
- フォルダごと削除すれば完全に消えます（パソコンのほかの場所には何も入れません）

## 動作環境

| 項目 | 内容 |
|---|---|
| OS | Windows 10 / 11（64bit） |
| GPU | NVIDIA（VRAM 16GB 推奨 / 12GB は試験対応） |
| ドライバー | NVIDIA の最新ドライバー |
| メモリ | 32GB 以上推奨（16GB クラスでも動作確認済み） |
| 空き容量 | 約 50GB |

AMD / Intel の GPU、Mac には対応していません。

## 動作確認した環境（1枚あたりの生成時間）

| GPU | メモリ | 4MP（1枚目） | 4MP（2枚目以降） | 16MP |
|---|---|---|---|---|
| RTX 4060 Ti 16GB | 13GB | 約 41 秒 | 約 15〜18 秒 | 約 88 秒 |
| RTX 5090 32GB | 64GB | 約 28 秒 | 約 5〜9 秒 | 約 19 秒 |

RTX 4060 Ti（メモリ13GB）でも、16MP を含む30回の生成がすべて完走しました（VRAM 最大 15.4GB、メモリ最大 12.2GB 使用）。

インストール時間：約 20 分（回線速度によります）

## 使い方

1. [Releases](../../releases) から最新の zip をダウンロードします。
2. **英数字だけの場所**に展開します（例：`C:\EasyH3`）。デスクトップや日本語名のフォルダは避けてください。
3. `EasyH3_Image.bat` をダブルクリックします。
   - 「Windows によって PC が保護されました」と出たら「詳細情報」→「実行」。
4. 利用条件を確認して `y` を入力すると、インストールが始まります。
5. 終わるとブラウザで ComfyUI が開き、EasyH3_Image が表示されます。
6. ① プロンプトに作りたい画像の説明を書いて、「実行」を押します。

2回目以降も `EasyH3_Image.bat` をダブルクリックするだけで起動します。

## 困ったとき

このツールは**無料のお試しツール**です。**動作の保証や個別のサポートはしていません。**

- もう一度 `EasyH3_Image.bat` をダブルクリックしてください。ダウンロードが途中で止まった場合は、続きから再開します。
- フォルダ内の `install_log.txt` の中身を ChatGPT や Claude などの AI に貼って、「このエラーの直し方を教えて」と聞くと、解決できることが多いです。

詳しくは同梱の `★最初に読んでね★.txt` をご覧ください。

## MiniMax H3 Image の利用条件（要点）

- EU・イギリス・韓国・アメリカでは利用できません。
- 法律に反する使い方、他人の権利（著作権・肖像権など）を侵害する使い方はできません。
- 本人の同意なく他人になりすますこと、未成年を傷つける内容、嫌がらせ・差別、偽情報の拡散、軍事目的などに使うことはできません。
- 作った画像をネットに公開するときは、**AI 生成であることをはっきり表示**してください。
- 作った画像を、ほかの AI モデル（H3 Image 以外）の学習に使うことはできません。
- 年間売上 100 万ドル超の方、他人向けのサービスとして提供する場合は MiniMax の許可が必要です。

全文：[`LICENSE_MiniMax-H3-Image.txt`](LICENSE_MiniMax-H3-Image.txt)
（原文：https://huggingface.co/MiniMaxAI/MiniMax-H3-Image/blob/main/LICENSE）

**違反の報告先**：X（旧Twitter）[@ai_nontan_room](https://x.com/ai_nontan_room) の DM

## ライセンス・クレジット

- **EasyH3 のスクリプト・ワークフロー・自動オープン拡張（EasyH3_Autoload）**：[MIT License](LICENSE)
- **MiniMax H3 Image**（モデル・本ツールには同梱せず、インストール時にダウンロード）
  MiniMax-H3-Image is licensed under the MiniMax-H3-Image Community License Agreement, Copyright © 2026 MiniMax. All Rights Reserved.（[NOTICE](NOTICE.txt)）
  モデルファイル配布元：[Comfy-Org/MiniMax-H3-Image](https://huggingface.co/Comfy-Org/MiniMax-H3-Image)
- **ComfyUI**（GPL-3.0・本ツールには同梱せず、公式配布物を自動ダウンロード）：https://github.com/comfyanonymous/ComfyUI
- **ワークフローの基本設定**：ComfyUI 公式テンプレート「MiniMax-H3-Image: Text to Image」（[Comfy-Org/workflow_templates](https://github.com/Comfy-Org/workflow_templates)、MIT License）を参考にしています。
- **7-Zip**（7zr.exe・展開用に自動ダウンロード）：https://www.7-zip.org/

作者：TAKATO（[@ai_nontan_room](https://x.com/ai_nontan_room) / YouTube「タカトAIラボ」）
