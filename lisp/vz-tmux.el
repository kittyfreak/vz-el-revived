;;; -*- Emacs-Lisp -*-
;;; vz-tmux.el --- tmux のペインの内容を vz-mode でリードオンリー表示する
;;; version 0.1.1   (2026.12.01, vz-el-revived)
;;;
;;; Copyright (c) 2026 Yoh-ichi Matsuda
;;; SPDX-License-Identifier: MIT
;;;
;;; Permission is hereby granted, free of charge, to any person obtaining a copy
;;; of this software and associated documentation files (the "Software"), to deal
;;; in the Software without restriction, including without limitation the rights
;;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;;; copies of the Software, and to permit persons to whom the Software is
;;; furnished to do so, subject to the following conditions:
;;;
;;; The above copyright notice and this permission notice shall be included in
;;; all copies or substantial portions of the Software.
;;;
;;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;;; SOFTWARE.
;;;
;;; このファイルは Anthropic の Claude の支援を受けて作成した。
;;; vz.el(GPL-2.0-or-later)を require して使うが、このファイル自体は
;;; MIT ライセンスである。tmux 連携の部分を自由に流用してよい。
;;; vz-el-revived: https://github.com/kittyfreak/vz-el-revived
;;;
;;; かつての常駐Vzの「DOS画面出力の参照」(Shift+ESC)に相当する機能。
;;; tmux capture-pane でペインの履歴全体を取り込み、vz-mode の
;;; リードオンリーバッファで開く。Vz のキー操作でバックスクロール、
;;; C-l による文字列取得、検索などができる。
;;;
;;; 使い方:
;;;   M-x vz-tmux-capture  (.emacs で Shift+ESC や ESC v に割り当てる)
;;;     tmux のペインを一覧から選んで取り込む。
;;;     何も入力せずリターンなら、いま tmux で見ているペイン。
;;;   tmux から: emacsclient -n -e '(vz-tmux-capture "%3")'
;;;     (付属の vz-tmux-view スクリプトを tmux のキーに割り当てる)
;;;
;;; 取り込んだバッファでのキー:
;;;   g      もう一度取り込む(最新の内容にする)
;;;   q      バッファを閉じる(ポップアップで開いた場合はポップアップも閉じる)
;;;   ESC c  q と同じ
;;;   ESC s  ファイルに保存(vz-save-file)

;; beginning of vz-tmux.el

(require 'vz)

;;;
;;; ユーザ・オプション
;;;

(defvar vz-tmux-program "tmux" "*tmux コマンド")

(defvar vz-tmux-global-args nil
  "*tmux に常に渡す引数。-L や -S で別のソケットを使う場合に指定する。
例: (setq vz-tmux-global-args (list \"-L\" \"work\"))")

(defvar vz-tmux-capture-args '("-p" "-J" "-S" "-")
  "*capture-pane に渡す引数。
-p 標準出力へ / -J 端末幅で折り返された行をつなぐ / -S - 履歴の先頭から")

(defvar vz-tmux-popup-use-terminal-colors t
  "*non-nil なら、ポップアップ(端末のフレーム)では端末の文字色・背景色を使う。
GUI 向けに Emacs の背景を白系にしていると、端末のフレームも白地になり、
端末のカーソル(白系)が見えなくなるため。nil なら Emacs の設定どおり。")

;;;
;;; 内部変数
;;;

(defvar vz-tmux-pane nil "このバッファに取り込んだ tmux ペインの ID(%番号)")
(make-variable-buffer-local 'vz-tmux-pane)
(put 'vz-tmux-pane 'permanent-local t)	; vz-mode の kill-all-local-variables 対策

(defvar vz-tmux-pane-history nil "ペイン選択の履歴")

;;;
;;; tmux の呼び出し
;;;

(defun vz-tmux-call (&rest args)
  "tmux を ARGS で実行し、出力を文字列で返す。失敗したらエラーにする。"
  (with-temp-buffer
    (let* ((coding-system-for-read 'utf-8)
	   (status (condition-case err
		       (apply #'call-process vz-tmux-program nil t nil
			      (append vz-tmux-global-args args))
		     (file-missing
		      (error "tmux が見つかりません: %s" vz-tmux-program)))))
      (unless (eq status 0)
	(error "tmux %s が失敗しました: %s" (car args)
	       (string-trim (buffer-string))))
      (buffer-string))))

(defconst vz-tmux-separator "::vz::"
  "tmux の書式出力の区切り(tmux はタブ文字を _ に置き換えてしまうため)")

(defconst vz-tmux-list-format
  (mapconcat #'identity
	     '("#{pane_id}" "#{session_name}" "#{window_index}" "#{pane_index}"
	       "#{window_name}" "#{pane_current_command}" "#{pane_current_path}"
	       "#{session_attached}" "#{window_active}" "#{pane_active}")
	     vz-tmux-separator)
  "list-panes の出力書式")

(defun vz-tmux-list-panes ()
  "全セッションのペインを (ID 表示用文字列 いま見ているペインか) のリストで返す。
いま tmux の画面に表示されている(アタッチ中のセッションで選択中の)
ペインを先頭に並べる。端末版 Emacs 自身が動いているペインは最後に回す。"
  (let ((own (and (not (display-graphic-p)) (getenv "TMUX_PANE")))
	cur others mine)
    (dolist (line (split-string
		   (vz-tmux-call "list-panes" "-a" "-F" vz-tmux-list-format)
		   "\n" t))
      (let* ((f (split-string line (regexp-quote vz-tmux-separator)))
	     (id (nth 0 f))
	     (current (and (not (equal (nth 7 f) "0"))
			   (equal (nth 8 f) "1")
			   (equal (nth 9 f) "1")))
	     (label (format "%-5s %-16s %-12s %-10s %s"
			    id
			    (format "%s:%s.%s" (nth 1 f) (nth 2 f) (nth 3 f))
			    (nth 4 f)
			    (nth 5 f)
			    (abbreviate-file-name (nth 6 f))))
	     (item (list id label current)))
	(cond ((equal id own) (push item mine))
	      (current (push item cur))
	      (t (push item others)))))
    (append (nreverse cur) (nreverse others) (nreverse mine))))

(defun vz-tmux-read-pane ()
  "tmux のペインを一覧から選ばせ、そのペイン ID を返す。"
  (let* ((panes (or (vz-tmux-list-panes)
		    (error "tmux のペインがありません")))
	 (cands (mapcar #'cadr panes))
	 (default (car cands))
	 ;; ミニバッファでも Vz のキー操作(C-e/C-x で履歴など)を使う
	 (minibuffer-local-must-match-map
	  (let ((m (copy-keymap vz-minibuffer-completion-map)))
	    (define-key m "\C-m" 'minibuffer-complete-and-exit)
	    (define-key m [(return)] 'minibuffer-complete-and-exit)
	    m))
	 (sel (completing-read
	       (format "tmux ペイン(リターンで %s): "
		       (car (split-string default)))
	       cands nil t nil 'vz-tmux-pane-history default)))
    (car (split-string sel))))

;;;
;;; 取り込み
;;;

(defun vz-tmux-capture (pane &optional popup)
  "tmux のペイン PANE の内容を取り込み、vz-mode のリードオンリーで表示する。
対話的に呼ぶとペインを一覧から選ぶ。POPUP が non-nil なら、
q で閉じたときにフレームも閉じる(tmux display-popup から使う場合)。"
  (interactive (list (vz-tmux-read-pane)))
  (let* ((info (split-string
		(string-trim-right
		 (vz-tmux-call "display-message" "-p" "-t" pane
			       (mapconcat #'identity
					  '("#{pane_id}"
					    "#{session_name}:#{window_index}.#{pane_index}"
					    "#{pane_current_path}")
					  vz-tmux-separator)))
		(regexp-quote vz-tmux-separator)))
	 (id (nth 0 info))
	 (target (nth 1 info))
	 (dir (nth 2 info))
	 (text (apply #'vz-tmux-call "capture-pane" "-t" id vz-tmux-capture-args))
	 (buf (get-buffer-create (format "*tmux %s*" target))))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
	(unless (eq major-mode 'vz-mode) (vz-mode))
	(erase-buffer)
	(insert text)
	;; -J は行末の空白を残すので、行末の空白と末尾の空行を取り除く
	(let ((delete-trailing-lines t))
	  (delete-trailing-whitespace)))
      (setq vz-tmux-pane id)
      (and dir (file-directory-p dir)
	   (setq default-directory (file-name-as-directory dir)))
      (set-buffer-modified-p nil)
      (setq buffer-read-only t)
      (vz-tmux-view-mode 1))
    (switch-to-buffer buf)
    ;; 最新の出力(末尾)を画面の下端に表示する
    ;; (最終行の改行の後ろではなく、最後の行の行頭にカーソルを置く)
    (goto-char (point-max))
    (skip-chars-backward "\n")
    (forward-line 0)
    (ignore-errors (recenter -1))
    (when popup
      (set-frame-parameter nil 'vz-tmux-popup t)
      ;; 端末のフレームでは、このフレームに限り既定の色を端末の色にする
      ;; (added 2026.12.01: 白地になってカーソルが見えなかった件)
      (and vz-tmux-popup-use-terminal-colors
	   (not (display-graphic-p))
	   (set-face-attribute 'default (selected-frame)
			       :foreground "unspecified-fg"
			       :background "unspecified-bg")))
    ;; tmux から呼ばれたとき、GUI の Emacs を前面に出す
    (if (display-graphic-p)
	(ignore-errors (select-frame-set-input-focus (selected-frame))))
    (message "tmux %s (%s) を取り込みました  g:再取り込み q:閉じる" target id)
    buf))

(defun vz-tmux-refresh ()
  "このバッファのペインを取り込み直す。"
  (interactive)
  (if vz-tmux-pane
      (vz-tmux-capture vz-tmux-pane)
    (error "tmux のキャプチャバッファではありません")))

(defun vz-tmux-quit ()
  "キャプチャバッファを閉じる。ポップアップで開いたフレームなら閉じる。"
  (interactive)
  (let ((frame (selected-frame)))
    (kill-buffer (current-buffer))
    (if (frame-parameter frame 'vz-tmux-popup)
	(delete-frame frame))))

(defvar vz-tmux-view-mode-map
  (let ((m (make-sparse-keymap)))
    (define-key m "g" 'vz-tmux-refresh)
    (define-key m "q" 'vz-tmux-quit)
    (define-key m "\ec" 'vz-tmux-quit)
    m)
  "キャプチャバッファで有効なキーマップ")

(define-minor-mode vz-tmux-view-mode
  "tmux のキャプチャバッファ用マイナーモード。
\\{vz-tmux-view-mode-map}"
  :lighter " tmux"
  :keymap vz-tmux-view-mode-map)

(provide 'vz-tmux)
;; end of vz-tmux.el
