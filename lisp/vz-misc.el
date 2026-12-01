;;; -*- Emacs-Lisp -*-
;;; vz-misc.el
;;; Copyright (C) 1994, 1995
;;; 古江 秀之 (PXB04553@niftyserve.or.jp)
;;; Copyright (C) 2002-2026
;;; 松田 陽一 (Yoh-ichi Matsuda) (matsuda@palnet.or.jp) (改変)
;;;
;;; vz-goto-matching-paren は GNU Emacs の simple.el、vz-compare-windows は
;;; compare-w.el (いずれも Copyright (C) Free Software Foundation, Inc.、GPL)
;;; を元にしている。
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
;;;   2002.02.12   vz-compare-windows を Emacs 20 の compare-w.el を元に改変 (松田 陽一)
;;;   2026.11      Emacs 29/30 対応・不具合修正・機能追加 (松田 陽一。Claude の支援による)
;;;     - vz-compare-windows: 結果判定の if を while の外へ戻した(原作の構造)
;;;     - vz-compare-windows: 1窓時に相手バッファのカーソルが戻る不具合を修正
;;;       (switch-to-buffer-preserve-window-point 対策として window-prev-buffers も更新)

;; beginning of vz-misc.el


;;;
;;; Function ``vz-goto-matching-paren'' based on:
;;;

;;; simple.el --- basic editing commands for Emacs

;; Copyright (C) 1985, 1986, 1987, 1993, 1994 Free Software Foundation, Inc.

;; This file is part of GNU Emacs.

(defun vz-goto-matching-paren ()
  "Vz:対応する()[]{}<>"
  ;; blink-matching-openをマネしました (^_^;
  ;;［］「」『』【】でも移動してくれるのはよしとしましょう。
  (interactive)
  (and (not (eobp))
       (or (bobp)
	   (not (memq (char-syntax (char-before (point))) '(?/ ?\\ ))))
       (let (blinkpos
	     mismatch
	     (oldpos (point))
	     (ch (char-syntax (char-after (point)))))
	 (cond ((char-equal ch ?\()
		(condition-case ()
		    (setq blinkpos (1- (scan-sexps oldpos 1)))
		  (error nil)))
	       ((char-equal ch ?\))
		(condition-case ()
		    (setq blinkpos (scan-sexps (1+ oldpos) -1))
		  (error nil))))
	 (and blinkpos (/= (char-syntax (char-after blinkpos))
			   ?\$)
	      (setq mismatch
		    (/= (char-after oldpos)
			(matching-paren (char-after blinkpos)))))
	 (if (or mismatch (not blinkpos))
	     (message "括弧が見つかりません")
	   (goto-char blinkpos)))))


;;;
;;; Function ``vz-compare-windows'' is based on:
;;;

;;; compare-w.el --- compare text between windows for Emacs.

;; Copyright (C) 1986, 1989, 1993, 1997 Free Software Foundation, Inc.

;; Maintainer: FSF

;; This file is part of GNU Emacs.


;; 2026.11.27 rewritten
;;  - 結果判定(一致/相違)の if が while ループの内側に入っていたのを、
;;    原作(vz074)どおりループの外に戻した。
;;  - 1窓表示時、相手バッファのカーソル位置が比較開始位置に戻る不具合を修正。
;;    原因: switch-to-buffer-preserve-window-point(Emacs 24.3 で追加、
;;    Emacs 26.1 から既定値が t)により、switch-to-buffer はバッファの point ではなく、
;;    ウィンドウが前回そのバッファを表示していたときの位置
;;    (window-prev-buffers に記録)を復元する。そのため goto-char で
;;    バッファの point を動かしても、表示し直すと元の位置に戻っていた。
;;    対策: 相手バッファの point と同時に window-prev-buffers の記録も更新する。

(defun vz-window-prev-buffer-point (buffer &optional window)
  "WINDOW が前回 BUFFER を表示していたときのカーソル位置(マーカー)を返す。
記録がなければ nil。"
  (let ((entry (assq buffer (window-prev-buffers window))))
    (and entry (markerp (nth 2 entry)) (nth 2 entry))))

(defun vz-set-other-buffer-point (buffer pos)
  "表示されていない BUFFER のカーソル位置を POS にする。
バッファの point と、選択ウィンドウの表示履歴の位置の両方を更新する。"
  (with-current-buffer buffer
    (goto-char pos))
  (let ((m (vz-window-prev-buffer-point buffer)))
    (and m (set-marker m pos buffer))))

(defun vz-compare-windows ()
  "Vz:テキストの比較"
  (interactive)
  ;; modified by FURUE Hideyuki, 95.8.13
  ;; modified by [yoh] 2002/02/12
  (let* (p1 p2 maxp1 maxp2 b1 b2 w2
	    (progress 1)
	    (opoint1 (point))
	    opoint2)
    (setq p1 (point) b1 (current-buffer))
    (setq w2 (next-window (selected-window)))
    (if (eq w2 (selected-window))
	(setq w2 (next-window (selected-window) nil 'visible)))

    ;; appended from Furue-san's code by [yoh] 2002/02/12
    (if (eq w2 (selected-window))
	;; 1窓: 相手は直前のバッファ。開始位置は、このウィンドウで
	;; 最後に見ていた位置(なければバッファの point)。
	(setq b2 (other-buffer)
	      p2 (or (let ((m (vz-window-prev-buffer-point b2)))
		       (and m (marker-position m)))
		     (with-current-buffer b2 (point))))
      (setq p2 (window-point w2)
	    b2 (window-buffer w2)))
    (setq opoint2 p2)
    (setq maxp1 (point-max))
    (with-current-buffer b2
      (push-mark p2 t)
      (setq maxp2 (point-max)))
    (push-mark)

    ;; 一致している文字数だけ双方を進める(compare-w.el と同じ方式)
    (while (> progress 0)
      (let ((size (min (- maxp1 p1) (- maxp2 p2)))
	    (case-fold-search nil))
	(setq progress (compare-buffer-substrings b2 p2 (+ size p2)
						  b1 p1 (+ size p1)))
	(setq progress (if (zerop progress) size (1- (abs progress))))
	(setq p1 (+ p1 progress) p2 (+ p2 progress))))

    ;; 結果(ループの外で1回だけ判定する)
    (if (and (= maxp1 p1) (= maxp2 p2))
	(progn
	  (goto-char opoint1)
	  (if (not (eq w2 (selected-window)))
	      (set-window-point w2 opoint2)
	    (vz-set-other-buffer-point b2 opoint2))
	  (message "一致しました"))
      (goto-char p1)
      (if (not (eq w2 (selected-window)))
	  (set-window-point w2 p2)
	(vz-set-other-buffer-point b2 p2))
      (message "相違があります"))

    (if (= (point) opoint1)
	(ding))))


;; end of vz-misc.el
