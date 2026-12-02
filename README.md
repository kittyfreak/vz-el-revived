# vz-el-revived

Vz エディタ風のキー操作を Emacs で実現する Emacs Lisp パッケージ **vz.el** を、現在の Emacs(29/30)で使えるように修正・機能追加したものです。

- 原作: vz.el version 0.7.4(1996年1月16日)古江 秀之 氏 作
- 本パッケージ: version **0.7.4+rev0.2**(2026年12月1日)松田 陽一 (Yoh-ichi Matsuda) 改変

> [!NOTE]
> 2026年の修正・機能追加は、Anthropic の AI アシスタント **Claude** の支援を受けて行いました。不具合の原因究明、修正、新機能のコードの作成、動作確認の多くは Claude によるものです。

## 原作 vz.el について

vz.el は、古江 秀之 氏が 1995～1996年に NIFTY-Serve の FEXT(エクステンダーフォーラム)で公開した、Mule(多国語版 Emacs)を MS-DOS の Vz エディタ風にする Emacs Lisp パッケージです。

- `vz-mode` というメジャーモードで、カーソル移動(`C-e` `C-x` `C-s` `C-d`)、語単位の移動(`C-a` `C-f`)、ブロック、カット&ペースト(`C-y` `C-j`)、検索(`C-q f` `C-r` `C-c`)、置換、マーク、ウィンドウ分割、ファイルメニューなど、Vz の主要な操作を提供します。
- 日本語の文字種(漢字・カタカナ・ひらがな・記号)の境目で区切る、Vz らしい語(文節)移動が特徴です。
- 原作の説明書・既知の相違点・改版履歴は、[original/vzel074/](original/vzel074/) にあります(readme、bugs、history など)。

Mule 2.3(Emacs 19 系)向けに作られたため、Emacs 20 以降では動かない部分がありました。松田が Emacs のバージョンアップに合わせて(主に 2002～2013年に)修正しながら使い続けてきたものを、2026年に現在の Emacs 向けに整理したのが本パッケージです。

## 主な修正と機能追加

詳細は [CHANGELOG.md](CHANGELOG.md) を参照してください。

### 不具合の修正

- `C-k z`(全角/半角変換)が `char-category` のエラーで動かなかった問題を修正。`-` と `~` が全角から半角に戻らない問題も修正
- `C-k x`(テキストの比較)で、1窓表示のとき相手バッファのカーソルが比較開始位置に戻る問題を修正
- `C-q f` で検索文字列を空のまま確定すると、直前に `C-l` で取得した検索文字列が消える問題を修正
- `C-l` を連続で押すと、途中経過の文字列が検索履歴に積み重なる問題を修正
- `C-q j`(指定行ジャンプ)、`C-k r`(Read only)、`S-F4` など、削除済みの関数や綴りの誤りで動かなかったキーを修正
- ファイルを開くたびに出ていた警告(`Making enable-local-variables buffer-local…`)を解消

### 機能追加

- **`vz-mode-everywhere`**: `.el` `.sh` `.py` など、Emacs が専用のメジャーモードを選ぶファイルも vz-mode で開く
- **全角カタカナ → 半角カタカナ変換**: `C-k z` のオプション。モードメニュー(`S-F1` または `ESC !`)の `K` で切り替え(ガ ⇔ ｶﾞ)
- **英数字と半角カナを別の語として扱う**: `abcｱｲｳ` を `abc` と `ｱｲｳ` の2語として、語移動・語削除・`C-l`・`C-k z` を行う
- **tmux 連携(vz-tmux.el)**: tmux のペインの内容(スクロールバック全体)を vz-mode のリードオンリーバッファで開く。かつての常駐 Vz の「DOS画面出力の参照」(`Shift+ESC`)に相当

## 動作環境

| 項目 | 内容 |
| --- | --- |
| Emacs | 30.2(作者の環境。GUI 版、WSL 上の GUI 版を含む)、29.3(テスト環境) |
| tmux(tmux 連携を使う場合) | 3.2 以降(ポップアップ表示に `display-popup` を使うため)。3.4 で動作確認 |
| OS | Linux(Ubuntu)、Windows の WSL |

Emacs 28 以前では動作を確認していません。

## ファイル構成

| パス | 内容 | ライセンス |
| --- | --- | --- |
| `lisp/vz.el` | 本体 | GPL-2.0-or-later |
| `lisp/vz-keys.el` | キー定義 | GPL-2.0-or-later |
| `lisp/vz-menu.el` | メニュー | GPL-2.0-or-later |
| `lisp/vz-misc.el` | テキストの比較、対応する括弧へのジャンプ | GPL-2.0-or-later |
| `lisp/vz-dired.el` | dired との連携(原作から変更なし) | GPL-2.0-or-later |
| `lisp/vz-more.el` | 常に Vz 風にするおまけ(読み込みのみ確認) | GPL-2.0-or-later |
| `lisp/vz-tmux.el` | tmux 連携(新規) | MIT |
| `bin/vz-tmux-view` | tmux から Emacs を呼び出すシェルスクリプト(新規) | MIT |
| `samples/dot.emacs` | `~/.emacs` の例 | MIT |
| `samples/dot.tmux.conf` | `~/.tmux.conf` の例 | Public domain(元の screen-keys.conf)+ 追加部分は MIT |
| `original/vzel074.lzh` | 原作のアーカイブ(当時のまま) | GPL-2.0-or-later |
| `original/vzel074/` | 原作のファイルを UTF-8 に変換したもの(参照用) | GPL-2.0-or-later |
| `COPYING` | GPL バージョン2 の全文(原作に同梱のもの) | — |
| `LICENSE-MIT` | MIT ライセンスの全文 | — |

## インストール

1. このリポジトリを取得します。

   ```sh
   git clone https://github.com/kittyfreak/vz-el-revived.git
   ```

2. `lisp/` の `*.el` を、Emacs の `load-path` が通ったディレクトリに置きます。以下は `~/lisp.emacs` に置く例です。

   ```sh
   mkdir -p ~/lisp.emacs
   cp vz-el-revived/lisp/*.el ~/lisp.emacs/
   ```

3. `~/.emacs`(または `~/.emacs.d/init.el`)に次を加えます。[samples/dot.emacs](samples/dot.emacs) も参考にしてください。

   ```elisp
   (add-to-list 'load-path (expand-file-name "~/lisp.emacs"))
   (require 'vz)
   (vz-mode-everywhere 1)   ; ファイルを常に vz-mode で開く(お好みで)
   ```

   `vz-mode-everywhere` を使わない場合は、`M-x vz-mode` で vz-mode に切り替えます。

4. (任意)バイトコンパイルすると動作が少し速くなります。`.el` を更新したときは、古い `.elc` を削除するか再コンパイルしてください。

   ```sh
   emacs -Q --batch -L ~/lisp.emacs -f batch-byte-compile ~/lisp.emacs/vz*.el
   ```

### tmux 連携を使う場合

1. `bin/vz-tmux-view` を `~/bin` などに置き、実行権限を付けます。

   ```sh
   mkdir -p ~/bin
   cp vz-el-revived/bin/vz-tmux-view ~/bin/
   chmod +x ~/bin/vz-tmux-view
   ```

2. `~/.emacs` に次を加えます。Emacs サーバーが必要です。

   ```elisp
   (require 'server)
   (unless (server-running-p) (server-start))
   (require 'vz-tmux)
   (global-set-key [S-escape] 'vz-tmux-capture)        ; Shift+ESC(GUI 版のみ)
   (define-key vz-mode-map [S-escape] 'vz-tmux-capture)
   (define-key vz-esc-map "v" 'vz-tmux-capture)        ; ESC v(端末版でも可)
   ```

3. `~/.tmux.conf` に次を加え、`tmux source-file ~/.tmux.conf` で読み込み直します。

   ```tmux
   bind v run-shell -b '~/bin/vz-tmux-view "#{pane_id}"'
   bind V display-popup -E -w 95% -h 95% '~/bin/vz-tmux-view -p'
   ```

   `v` と `V` が既に使われていないか、`tmux list-keys -T prefix` で確認してください。

## 使い方

### 基本

vz-mode のキー操作は、原作の Vz 風の割り当てです。キーの一覧は [lisp/vz-keys.el](lisp/vz-keys.el)、Vz との違いは [original/vzel074/bugs](original/vzel074/bugs) を参照してください。主なものは次のとおりです。

| キー | 動作 |
| --- | --- |
| `C-e` `C-x` `C-s` `C-d` | カーソル ↑ ↓ ← → |
| `C-a` `C-f` | 1語 ← → |
| `C-r` `C-c` | ページアップ/ページダウン(検索モード [S] では前/次を検索) |
| `C-l` | カーソル位置の語を検索文字列として取得(押すたびに伸びる) |
| `C-q f` | 検索文字列の入力 |
| `C-@` | ページングモード [P] と検索モード [S] の切り替え |
| `C-b` / `C-y` / `C-j` | ブロック開始 / 行・ブロックの削除 / 挿入 |
| `C-k z` | 全角/半角変換 |
| `C-k x` | 2つのバッファのテキストを比較 |
| `F1` / `ESC 1` | ファイルメニュー |
| `S-F1` / `ESC !` | モードメニュー |

### ファイルを常に vz-mode で開く(vz-mode-everywhere)

`(vz-mode-everywhere 1)` を有効にすると、1行目の `-*- mode -*-`、末尾の Local Variables、1行目の `#!`、拡張子のどれでモードが決まるファイルも vz-mode で開きます。新規バッファも vz-mode になります。

- 画像・アーカイブなど(`vz-mode-everywhere-exclude-modes`)は、元のモードで開きます。
- 一時的に元の動作に戻すには `M-x vz-mode-everywhere` を実行します。
- Emacs の内部関数 `set-auto-mode-0` を利用しているため、将来の Emacs で動かなくなる可能性があります。

### 全角カタカナ → 半角カタカナ変換

`C-k z` は、カーソル位置の語の全角/半角を切り替えます。初期設定では、全角→半角の変換は英数字と記号だけです。

モードメニュー(`S-F1` または `ESC !`)の `K`(半角カナ変換)を ON にすると、全角カタカナも半角カタカナに変換します。

- 濁点・半濁点は2文字になります(ガ ⇔ ｶﾞ、パ ⇔ ﾊﾟ)。
- ひらがな、漢字、半角カナにない文字(ヰ ヱ ヵ ヶ)は変換しません。

### tmux のペインを vz-mode で見る(vz-tmux)

| 操作 | 動作 |
| --- | --- |
| Emacs で `Shift+ESC`(GUI)または `ESC v` | tmux の全ペインの一覧から選んで開く。空のまま RET で、いま tmux で見ているペイン |
| tmux で `prefix v` | 現在のペインを、起動中の Emacs で開く |
| tmux で `prefix V` | 現在のペインの上に、Emacs をポップアップで開く |

開いたバッファは vz-mode のリードオンリーで、カーソルは最後の行にあります。端末幅で折り返された行は1行につないであります。

| キー | 動作 |
| --- | --- |
| `C-r` `C-c` など | 通常の vz-mode と同じ(バックスクロール、`C-l` による検索文字列の取得、検索) |
| `g` | もう一度取り込む(最新の内容にする) |
| `q` / `ESC c` | 閉じる(ポップアップの場合はポップアップも閉じる) |
| `ESC s` | ファイルに保存 |

- 取り込めるのは tmux の履歴の範囲(既定 2000 行)までです。増やすには `~/.tmux.conf` に `set -g history-limit 50000` などを加えます。
- ポップアップ(`prefix V`)では、Emacs の色の設定ではなく端末の文字色・背景色で表示します。Emacs の背景を白系にしていると、端末のカーソルが見えなくなるためです。Emacs の色で表示したい場合は `(setq vz-tmux-popup-use-terminal-colors nil)` とします。
- 端末では `Shift+ESC` を `ESC` と区別できないため、端末版の Emacs では `ESC v` を使ってください。
- Emacs と tmux が別のソケットで動いている場合(`tmux -L` など)は、`vz-tmux-global-args` で指定します。

## ライセンス

- 古江 秀之 氏の原作に由来するファイルは、原作と同じ **GNU General Public License バージョン2 またはそれ以降(GPL-2.0-or-later)** です。全文は [COPYING](COPYING) を参照してください。改変した旨と日付は、各ファイルの冒頭と [CHANGELOG.md](CHANGELOG.md) に記載しています。
- 新規に作成した `lisp/vz-tmux.el`、`bin/vz-tmux-view`、`samples/` は **MIT ライセンス** です。全文は [LICENSE-MIT](LICENSE-MIT) を参照してください。tmux 連携の部分は、他のパッケージにも自由に流用してください。
- 各ファイルの冒頭に `SPDX-License-Identifier` を記載しています。

## 免責とサポート方針

- 本パッケージは **無保証** です。利用によって生じたいかなる損害についても、作者は責任を負いません。
- **機能追加の要望には応じません。** 欲しい機能があれば、Claude などの AI(LLM)に依頼して、本パッケージをフォークしてください。**フォークは大歓迎です。**
- **不具合の修正には、基本的には対応したいと考えています。** ただし、いつ対応するかは保証できません。不具合は GitHub の Issues でお知らせください。

## VZ Editor との関係

- 本パッケージは、VZ Editor(c.mos 氏 作、株式会社ビレッジセンター 発売)の操作を模倣したもので、VZ Editor の公式製品・関連製品ではありません。
- **本パッケージについて、c.mos 氏やビレッジセンターの関係者の方々に問い合わせることは、厳に慎んでください。**
- 原作 vz.el の作者 古江 秀之 氏の連絡先(ソース中のメールアドレス)は1996年当時のものです。本パッケージについての問い合わせは、本リポジトリの Issues にお願いします。

## 謝辞

- vz.el の原作者 古江 秀之 氏
- Emacs 20 向けの修正をされた K.Fujii 氏
- VZ Editor の作者 c.mos 氏
- 原作の開発を支えた NIFTY-Serve エクステンダーフォーラム(FEXT)の皆さん
