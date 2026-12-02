# 変更履歴

原作 vz.el 0.7.4(1996年1月16日、古江 秀之 氏)からの変更を記録します。原作の改版履歴は [original/vzel074/history](original/vzel074/history) を参照してください。

## 0.7.4+rev0.2(2026-12-01)

### 不具合の修正

| ファイル | 内容 |
| --- | --- |
| vz-tmux.el | ポップアップ(`prefix V`)で、Emacs の背景を白系にしていると白地で表示され、端末のカーソル(白系)が見えなかった。ポップアップのフレームでは端末の文字色・背景色を使うよう修正。オプション `vz-tmux-popup-use-terminal-colors`(既定で有効)で切り替えられる |

### その他の変更

- `vz-mode-version` を `"0.7.4+rev0.2"` に変更
- README.md に、ポップアップの色についての説明を追記

## 0.7.4+rev0.1(2026-12-01)

松田 陽一 (Yoh-ichi Matsuda) による改変。Anthropic の Claude の支援を受けて行いました。動作確認は Emacs 29.3 と 30.2 です。

### 不具合の修正

| ファイル | 内容 |
| --- | --- |
| vz.el | `vz-toggle-zenhan`(`C-k z`): Mule 2.x の関数 `char-category` が現在の Emacs に存在せず、エラーで動かなかった。`category-set-mnemonics` と `char-category-set` に置換 |
| vz.el | `vz-toggle-zenhan`: `-` と `~` は全角にすると U+2212「−」と U+301C「〜」になり、判定条件 `[AKLc]` に当てはまらず半角に戻らなかった。判定をカテゴリ `j`(JIS X 0208 の文字)に変更 |
| vz-misc.el | `vz-compare-windows`(`C-k x`): 1窓表示のとき、相手バッファのカーソルが比較開始位置に戻っていた。原因は `switch-to-buffer-preserve-window-point`(Emacs 24.3 で追加、Emacs 26.1 から既定値が t)で、`window-prev-buffers` の記録も更新するよう修正 |
| vz-misc.el | `vz-compare-windows`: 結果を判定する `if` が `while` ループの内側に入っていた(メッセージが2回出ていた)。原作どおりループの外に戻した |
| vz.el | `vz-set-search-string`(`C-q f`): 空のまま確定すると、直前に `C-l` で取得した検索文字列が消えていた。Emacs 19.28 までは空の入力も履歴に追加されていたが、Emacs 19.29 から追加されなくなった(Emacs 付属の etc/NEWS.19)ため。先頭が空文字列のときだけ取り除くよう修正 |
| vz.el | `vz-get-search-string`(`C-l`): 連続で押すと、途中経過の文字列や同じ文字列が検索履歴に積み重なっていた。連続押下中は履歴の先頭を書き換えるよう変更 |
| vz.el | `vz-get-search-string`: `%` を含む文字列で `message` が誤動作していたのを修正 |
| vz.el | `vz-char-type`: 半角カナが記号(3)扱いになっていた。判定の順序を修正 |
| vz-menu.el | `vz-popup-window-for-number`: 削除済みの `string-to-int` を `string-to-number` に置換(`C-q j` などが動かなかった) |
| vz.el | `vz-find-tag`(`S-F10`): `string-to-int` を置換。カーソル行が「ファイル名:行番号:」の形でないときのエラーも修正 |
| vz.el, vz-keys.el | 削除済みの `toggle-read-only` の代わりに `vz-toggle-read-only` を新設(`C-k r`、`C-q v`、サブメニューの V) |
| vz-keys.el | `S-F4`: 未定義の `vz-change-window-height` を `vz-change-window-size` に修正 |
| vz-keys.el | ミニバッファの `C-q s`: `begining-of-line` の綴りの誤りを修正 |
| vz-keys.el | MS-DOS 用の定義 `(meta Shift ...)` を `(meta shift ...)` に修正 |
| vz.el | `vz-make-buffer-menu` の別名先の綴りの誤り(`vz-bufer-menu`)を修正 |
| vz.el | `vz-mode`: `enable-local-variables` をバッファローカルにしていたため、ファイルを開くたびに警告が出ていた。`local-enable-local-variables` に変更 |
| vz.el | `vz-mode`: Emacs 26 で削除された `default-major-mode` の設定をコメントアウト |
| vz-menu.el | `vz-menu`: 文字キーで項目を切り替えたとき、その項目の表示(ON/OFF)が更新されなかった |
| vz-more.el | 旧式のバッククォート記法、`mode-line-mc-status`、`default-major-mode` を現行のものに置換(読み込めることのみ確認) |

### 機能追加

| ファイル | 内容 |
| --- | --- |
| vz.el | `vz-mode-everywhere`: `-*-` 行、Local Variables の `mode:`、`#!` 行、拡張子のどれでモードが決まるファイルも vz-mode で開くグローバルマイナーモード |
| vz.el | `vz-zenhan-katakana`: `C-k z` とブロックの全角→半角変換で、全角カタカナも半角カタカナにするオプション。モードメニューの `K` で切り替え |
| vz.el | `vz-script-boundary-p`: 英数字と半角カナが隣り合う所を語の境目として扱う。語移動、語削除、`C-l`、`C-k z` に適用 |
| vz-tmux.el(新規) | tmux のペインの内容を vz-mode のリードオンリーバッファで開く `vz-tmux-capture` など |
| bin/vz-tmux-view(新規) | tmux のキーから Emacs(emacsclient)を呼び出すシェルスクリプト |

### その他の変更

- `vz-mode-version` を `"0.7.4+rev0.1"` に変更(原作では `"0.7.3"` のままだった)
- 現行の Emacs で警告が出る記法を置換: `lsh` → `ash`、`goto-line` → `forward-line`、`delete-backward-char` → `delete-char`、`mapcar` → `mapc`(戻り値を使わない箇所)、`save-excursion` + `set-buffer` → `with-current-buffer`
- 各ファイルの冒頭に、ライセンス(SPDX)と改変履歴を記載
- 使用していなかった `vzcompare-w.el` を削除

## 1998～2013年の改変(参考)

本リポジトリ以前に、Emacs のバージョンアップに合わせて行われた改変です。ソース中のコメントに記録が残っています。

| 時期 | 改変者 | 内容 |
| --- | --- | --- |
| 1998-11-19 | K.Fujii 氏 | `vz-char-type` を Emacs 20 向けに書き換え |
| 2002 | 松田 陽一 | Emacs 20 対応(`zenkaku-region` → `japanese-zenkaku-region` など)、`vz-compare-windows` を Emacs 20 の compare-w.el を元に改変、置換時の大文字・小文字の不具合修正 |
| 2002-03-12 | 松田 陽一 | モードラインの表示を Emacs 20 向けに変更(`mode-line-mc-status` → `mode-line-mule-info`) |
| 時期不明 | 松田 陽一 | キー定義とバッククォートの記法を新しい Emacs 向けに変更 |
| 2013 | 松田 陽一 | Emacs 23 対応(`vz-char-type`、`vz-toggle-zenhan`) |
