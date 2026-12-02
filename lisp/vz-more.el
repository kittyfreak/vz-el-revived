;;; -*- Emacs-Lisp -*-
;;; vz-more.el
;;; version 0.7.4+rev0.2   (2026.12.01, vz-el-revived)
;;;   原作: version 0.7.4   (95.1.16)
;;; Copyright (C) 1994, 1995, 1996
;;; 古江 秀之 (PXB04553@niftyserve.or.jp)
;;; Copyright (C) 2026
;;; 松田 陽一 (Yoh-ichi Matsuda) (改変)
;;;
;;; SPDX-License-Identifier: GPL-2.0-or-later
;;;
;;; This program is free software; you can redistribute it and/or modify
;;; it under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either versions 2, or (at your option)
;;; any later version.
;;; (ライセンス全文はリポジトリの COPYING を参照)
;;;
;;; vz-el-revived: https://github.com/kittyfreak/vz-el-revived
;;; 原作 vz.el 0.7.4 からの変更点の詳細は CHANGELOG.md を参照。
;;;
;;; 改変履歴(GPL v2 第2条 a 項による、変更した旨と日付の表示):
;;;   2026.11      Emacs 29/30 対応・不具合修正・機能追加 (松田 陽一。Claude の支援による)
;;;     - 旧式バッククォート、mode-line-mc-status、default-major-mode を現行の記法に置換
;;;       (読み込めることのみ確認。日常的な動作は未確認)

;; beginning of vz-more.el

;; vz-more.elはオマケです。

;; ＜vz-more.elって何？＞
;; c-mode, text-mode, emacs-lisp-modeなど必要ないという過激な方は、
;; (require 'vz)
;;  のかわりに
;; (require 'vz-more)
;; にすると、ほとんどの場面でvz風にできます。

(kill-all-local-variables)

(setq vz-mode-map (copy-keymap global-map))
(setq vz-minibuffer-map (copy-keymap minibuffer-local-map))

(load "vz" nil)

(use-global-map vz-mode-map)

;minibufferのキーマップってどうやって変えるんだろ？
;minibuffer-setup-hookでuse-local-mapするのかなー？
(setq minibuffer-local-map
      (copy-keymap vz-minibuffer-map))
(setq minibuffer-local-completion-map
      (copy-keymap vz-minibuffer-completion-map))
(setq minibuffer-local-ns-map
      (copy-keymap vz-minibuffer-map))
(setq minibuffer-local-must-match-map
      (copy-keymap vz-minibuffer-completion-map))
(setq read-expression-map
      (copy-keymap vz-minibuffer-map))
(define-key minibuffer-local-ns-map
  " " 'exit-minibuffer)
(define-key minibuffer-local-ns-map
  "\C-i" 'exit-minibuffer)
(define-key minibuffer-local-ns-map
  "?" 'self-insert-and-exit)
(define-key minibuffer-local-must-match-map
  "\C-m" 'minibuffer-complete-and-exit)
(define-key minibuffer-local-must-match-map
  "\C-j" 'minibuffer-complete-and-exit)
;;(define-key read-expression-map
;;  "\M-\t" 'lisp-complete-symbol)

(let ((c 0))
  (while (<= c 32)
    (modify-syntax-entry c " ")
    (setq c (1+ c))))

(modify-syntax-entry ?$ "w")
(modify-syntax-entry ?_ "w")
(modify-syntax-entry ?< "(>")
(modify-syntax-entry ?> ")<")
(modify-syntax-entry ?{ "(}")
(modify-syntax-entry ?} "){")

(setq scroll-step 1)
(setq next-line-add-newlines nil)
(setq blink-matching-paren nil)
(setq case-replace nil)
(setq truncate-lines nil)
;;(setq truncate-partial-width-windows nil)
;;(setq auto-mode-alist '(("^.*$" . vz-mode)))
(setq auto-mode-alist nil)
;; modified 2026.11.27
;; default-major-mode は Emacs 26 で削除。旧式バッククォート (` ...) と
;; mode-line-mc-status (Mule 2.x) も現在の Emacs では使えないため置き換え。
;(setq default-major-mode 'fundamental-mode)
;(setq initial-major-mode default-major-mode)
(setq-default major-mode 'fundamental-mode)
(setq initial-major-mode 'fundamental-mode)
(setq enable-local-variables nil)

;;一応mode-nameも入れるべきでしょうか？
(setq-default mode-line-format
	      `(""
		"[" (vz-search-flag "S" "P")    "]"
		"[" (vz-block-mark-pos "B" " ") "]"
		"[" (overwrite-mode "O" " ")    "] "
		,(if (string< "19.29" emacs-version)
		     "(L%5l:%5c)" "(L%5l)")
		" ["
		vz-indicator
		"] "
		mode-line-mule-info
		"%1*%1+ %15b"
		))

(defun vz-update-cursor ()
  (aset (setq vz-indicator (make-string 16 ?-))
	(/ (ash (1- (point)) 4) (1+ (buffer-size))) ?+)
  (and vz-block-overlay
       (move-overlay vz-block-overlay vz-block-mark-line
		     (save-excursion (beginning-of-line) (point)))))

(run-hooks 'vz-mode-hook)

(provide 'vz-more)
;; end of vz-more.el
