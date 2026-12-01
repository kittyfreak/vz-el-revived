;;; -*- Emacs-Lisp -*-
;;; dot.emacs --- vz-el-revived を使う ~/.emacs の例
;;;
;;; Copyright (c) 2026 Yoh-ichi Matsuda
;;; SPDX-License-Identifier: MIT  (全文はリポジトリの LICENSE-MIT を参照)
;;;
;;; 作者(松田)が実際に使っている ~/.emacs を、他の環境でも動くように
;;; 整理したもの。必要な部分を ~/.emacs(または ~/.emacs.d/init.el)に
;;; 写して使う。

;;;-----------------------------------------------------------------
;;; 文字コード
;;;-----------------------------------------------------------------
(set-terminal-coding-system 'utf-8-unix)
(set-file-name-coding-system 'utf-8-unix)

;;;-----------------------------------------------------------------
;;; vz-el-revived の読み込み
;;;   lisp/ の *.el を置いたディレクトリを load-path に加える。
;;;-----------------------------------------------------------------
(add-to-list 'load-path (expand-file-name "~/lisp.emacs"))

(require 'vz)

;; ファイルを開いたら(画像・アーカイブなどを除き)常に vz-mode にする。
;; -*- 行や #! 行のあるファイル(.el, .sh, .py など)も vz-mode になる。
;; 一時的に元の動作に戻すには M-x vz-mode-everywhere。
(vz-mode-everywhere 1)

;;;-----------------------------------------------------------------
;;; vz-mode のキー割り当ての変更(お好みで)
;;;-----------------------------------------------------------------
;; ESC e をシェルに
(define-key vz-esc-map "e" 'shell)
;; M-w を Emacs 本来のコピーに
(define-key vz-mode-map "\M-w" 'kill-ring-save)
;; C-k v, C-k C-v を Emacs 本来のヤンク(貼り付け)に
(define-key vz-C-k-map "v" 'yank)
(define-key vz-C-k-map "\C-v" 'yank)

;;;-----------------------------------------------------------------
;;; 日本語入力(mozc を使う場合のみ。emacs-mozc が必要)
;;;-----------------------------------------------------------------
;(require 'mozc)
;(setq default-input-method "japanese-mozc")
;(global-set-key "\C-o" 'toggle-input-method)
;(define-key vz-mode-map "\C-o" 'toggle-input-method)

;;;-----------------------------------------------------------------
;;; tmux のペインの内容を vz-mode でリードオンリー表示する
;;; (常駐Vz の「DOS画面出力の参照」相当。lisp/vz-tmux.el を参照)
;;;-----------------------------------------------------------------
;; tmux 側(prefix + v など)から emacsclient で呼び出すため、
;; Emacs サーバーを起動しておく(既に別の Emacs が起動していれば何もしない)。
(require 'server)
(unless (server-running-p) (server-start))

(require 'vz-tmux)
;; Shift+ESC: GUI 版 Emacs でのみ使える(端末では Shift+ESC を区別できない)
(global-set-key [S-escape] 'vz-tmux-capture)
(define-key vz-mode-map [S-escape] 'vz-tmux-capture)
;; ESC v: 端末版でも使える
(define-key vz-esc-map "v" 'vz-tmux-capture)

;;;-----------------------------------------------------------------
;;; 文字コードを指定してファイルを開き直す(ESC h)
;;;-----------------------------------------------------------------
(defun find-alternate-file-with-coding-system (CODINGSYSTEM)
  "CODINGSYSTEM を指定して、現在のファイルを開き直す。"
  (interactive (list
                (read-coding-system
                 (format "Coding system for find-alternate-file(default %s): "
                         buffer-file-coding-system)
                 buffer-file-coding-system)))
  (let ((coding-system-for-read CODINGSYSTEM)
        (coding-system-for-write CODINGSYSTEM))
    (call-interactively 'find-alternate-file)))

(define-key vz-esc-map "h" 'find-alternate-file-with-coding-system)

;;; end of dot.emacs
