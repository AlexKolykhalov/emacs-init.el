;;; -*- lexical-binding: nil; -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Auto completion
(setq completion-ignore-case t)
(setq tab-always-indent 'complete)

;; Basic LSP optimization
(setq gc-cons-threshold (* 100 1024 1024))   ; 100 МБ for garbadge collector
(setq read-process-output-max (* 1024 1024)) ; 1 МБ reading buffer from processes
(with-eval-after-load 'project               ; Do not scan .venv
  (add-to-list 'project-vc-ignores "./.venv/")
  )

;; Eldoc
(setq eldoc-echo-area-use-multiline-p nil)

;; Find-dired
(setq find-ls-option '("-exec ls -ldh {} +" . ""))

;; google-chrome browser by default (open html file C-v)
(setq browse-url-browser-function 'browse-url-generic
      browse-url-generic-program "google-chrome-stable")

;; disable lockfiles & disable emacs autosave & lockfiles
(setq tramp-auto-save-directory "~/.emacs.d/auto-save-list")
(setq make-backup-files nil)

;; position of the buffers
(setq display-buffer-alist
      '(
	("\\*Help\\*"
	 (display-buffer-reuse-mode-window display-buffer-below-selected)
	 (dedicated . t))
	("\\*vc-git-stash*\\*"
	 (display-buffer-use-some-window))
	("\\*Warnings\\*"
	 (display-buffer-reuse-mode-window display-buffer-at-bottom)
	 (dedicated . t)
	 (window-height . 5))
	("\\*eldoc\\*"
	 (display-buffer-reuse-mode-window display-buffer-below-selected)
	 (window-height . 10)
	 (dedicated . t))
	("\\*Python\\*"
	 (display-buffer-reuse-mode-window display-buffer-below-selected)
	 (window-height . 10)
	 (dedicated . t))
	("\\*Shell Command Output\\*"
	 (display-buffer-reuse-mode-window display-buffer-below-selected)
	 (window-height . 10)
	 (dedicated . t))
	))

;; custom color for `${ }` in JS files & EJS templates
(defun custom-face ()
  (font-lock-add-keywords
   nil
   '(("<%[^%]*%>"   0 'ef-themes-heading-4 t) "<% %>"
     ("\$\{[^}]+\}" 0 'ef-themes-heading-4 t) "${ }")
   )
  )

(use-package bookmark
  :ensure nil ; built-in, no need to download it
  :init
  ;; Force Emacs to generate the Bookmark List on startup
  (setq initial-buffer-choice
        (lambda ()
          (bookmark-bmenu-list)
          (get-buffer "*Bookmark List*")))
  :config
  (add-hook 'emacs-startup-hook
            (lambda ()
	      ;; Split the screen vertically
              (split-window-right)
	      ;; GNU Emacs in the left
              (display-about-screen)
	      ;; Bookmark List in the right
              (set-window-buffer (next-window) (get-buffer "*Bookmark List*"))
              ;; Make the right window active
              (select-window (next-window)))))

(use-package corfu
  :ensure t
  :init
  (global-corfu-mode)
  (corfu-history-mode)
  :custom
  (corfu-auto nil)           ; only by Tab
  (corfu-cycle t)            ; cyclic iteration
  (corfu-preselect 'prompt)  ; don't choose first element by default
  (corfu-preview-current nil)
  (corfu-on-exact-match 'show)
  :config
  (setq corfu-max-width 200)
  :bind
  (:map corfu-map
	("C-n" . corfu-next)
	("C-p" . corfu-previous)))

(use-package cape
  :ensure t
  :after eglot
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-elisp-block)
  (add-to-list 'completion-at-point-functions #'cape-history)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  (add-to-list 'completion-at-point-functions #'cape-abbrev)
  :config
  (advice-add 'elgot-completion-at-point :around #'cape-wrap-buster)
  (advice-add 'elgot-completion-at-point :around
	      (lambda (orig-fn &rest args) (cape-wrap-properties orig-fn :exclusive 'no)))
  ;; Bind dedicated completion commands
  ;; Alternative prefix keys: C-c p, M-p, M-+, ...
  :bind (("C-c p p" . completion-at-point) ;; capf
         ("C-c p t" . complete-tag)        ;; etags
         ("C-c p d" . cape-dabbrev)        ;; or dabbrev-completion
         ("C-c p h" . cape-history)
         ("C-c p f" . cape-file)
         ("C-c p k" . cape-keyord)
         ("C-c p s" . cape-elisp-symbol)
         ("C-c p e" . cape-elisp-block)
         ("C-c p a" . cape-abbrev)
         ("C-c p l" . cape-line)
         ("C-c p w" . cape-dict)
         ("C-c p :" . cape-emoji)
         ("C-c p \\" . cape-tex)
         ("C-c p _" . cape-tex)
         ("C-c p ^" . cape-tex)
         ("C-c p &" . cape-sgml)
         ("C-c p r" . cape-rfc1345))
  )

(use-package xah-fly-keys
  :ensure t
  :init
  (xah-fly-keys t)
  :bind
  (:map xah-fly-insert-map
	("<f8>"  . nil)
	("C-p"   . xah-fly-command-mode-activate)
	("C-SPC" . dabbrev-completion))
  (:map xah-fly-command-map
	("SPC SPC" . nil)
	("="       . nil)
	("-"       . nil)
	("'"       . nil)
	("3"       . nil)
	("C-SPC"   . dabbrev-completion)
	("SPC w j" . xref-find-references)
	("SPC w l" . xref-go-back)
	("g"       . xah-select-line)
	("SPC i l" . rename-buffer)
	("SPC i w" . 'find-dired)
	("SPC i q" . 'grep)
	("SPC l q" . 'sql-postgres)
	("SPC l 9" . 'async-shell-command)
	("SPC l s" . flymake-goto-next-error)
	("SPC l d" . flymake-show-project-diagnostics)
	("SPC l c" . eldoc)
	("SPC l z" . eglot-code-actions)
	("SPC / s" . 'diff-split-hunk)
	("SPC / x" . 'diff-hunk-kill))
  )

(use-package css-mode
  :config (setq css-indent-offset 2)
  )

(use-package dired
  :config
  (setq dired-listing-switches "-lah --group-directories-first") ;; sorting Dired
  (define-key dired-mode-map [remap xah-smart-delete] 'dired-flag-file-deletion)
  (define-key dired-mode-map [remap xah-backward-left-bracket] 'dired-mark)
  (define-key dired-mode-map [remap backward-word] 'dired-unmark)
  (define-key dired-mode-map [remap xah-cut-line-or-region] 'dired-do-flagged-delete)
  :bind
  (:map dired-mode-map
	("<f5>" . revert-buffer)
	)
  )

(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-events-buffer-config '(:size 0 :format short))
  (eglot-max-file-watches 5000)
  (eglot-report-progress nil)
  (eglot-send-changes-idle-time 0.5)
  (eglot-code-action-indications nil)
  (eglot-ignored-server-capabilities
   '(:documentOnTypeFormattingProvider
     :documentHighlightProvider
     :inlayHintProvider
     :semanticTokensProvider))
  :mode (("\\.js\\'" . js-mode)
	 ("\\.py\\'" . python-mode)
	 ("\\.go\\'" . go-ts-mode))
  :hook ((js-mode . eglot-ensure)
	 ((python-mode python-ts-mode) . eglot-ensure)
	 (go-ts-mode . eglot-ensure))
  :config
  (add-to-list 'eglot-server-programs
	       `((python-mode python-ts-mode) . ("/home/alex2/Documents/work/python/statistic/.venv/bin/pyright-langserver" "--stdio")))
  )

(use-package ediff
  :config
  (setq ediff-split-window-function 'split-window-horizontally)
  (setq ediff-window-setup-function 'ediff-setup-windows-plain)
  :bind
  (("<f12>" . ediff)
   ("<f6>"  . ediff-previous-difference)
   ("<f7>"  . ediff-next-difference))
  )

(use-package doc-view
  :config
  (setq doc-view-continuous t))

(use-package ibuffer
  :config
  (define-key ibuffer-mode-map [remap xah-smart-delete] 'ibuffer-mark-for-delete)
  (define-key ibuffer-mode-map [remap xah-backward-left-bracket] 'ibuffer-mark-forward)
  (define-key ibuffer-mode-map [remap backward-word] 'ibuffer-unmark-forward)
  (define-key ibuffer-mode-map [remap xah-cut-line-or-region] 'ibuffer-do-kill-on-deletion-marks)
  :bind
  (:map ibuffer-mode-map
	("<f5>" . ibuffer-update)
	)
  )

(use-package isearch
  :bind
  (:map isearch-mode-map
	("<f8>" . isearch-repeat-forward)
	("<f9>" . isearch-repeat-backward)
	)
  )

(use-package js
  :config (setq js-indent-level 2)
  :hook ((js-mode . custom-face))
  )

(use-package sql
  :bind
  (:map sql-mode-map
	("<f5>" . 'sql-send-region))
  )

(use-package minibuffer
  :bind
  (:map minibuffer-local-map
	("C-r" . next-history-element)
	("C-t" . previous-history-element)
	)
  )

(use-package vc-dir
  :config
  (define-key vc-dir-mode-map [remap xah-backward-left-bracket] 'vc-dir-mark)
  (define-key vc-dir-mode-map [remap backward-word] 'vc-dir-unmark)
  :bind
  (:map vc-dir-mode-map
	("+"    . nil)
	("<f5>" . vc-dir-refresh)
	)
  )

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auth-source-save-behavior nil)
 '(blink-cursor-mode nil)
 '(custom-enabled-themes '(ef-maris-dark))
 '(custom-safe-themes
   '("01a9797244146bbae39b18ef37e6f2ca5bebded90d9fe3a2f342a9e863aaa4fd"
     "aff0396925324838889f011fd3f5a0b91652b88f5fd0611f7b10021cc76f9e09"
     "97283a649cf1ffd7be84dde08b45a41faa2a77c34a4832d3884c7f7bba53f3f5"
     "ed1b7b4db911724b2767d4b6ad240f5f238a6c07e98fff8823debcfb2f7d820a"
     default))
 '(fringe-mode '(13 . 13) nil (fringe))
 '(menu-bar-mode nil)
 '(package-selected-packages '(cape cape- corfu ef-themes xah-fly-keys))
 '(safe-local-variable-values
   '((python-shell-interpreter
      . "/home/alex2/Documents/work/python/statistic/.venv/bin/python")))
 '(scroll-bar-mode nil)
 '(size-indication-mode t)
 '(sql-postgres-options '("-P" "pager=off"))
 '(tool-bar-mode nil)
 '(tooltip-mode nil)
 '(vc-annotate-background-mode t))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Adwaita Mono" :foundry "UKWN" :slant normal :weight regular :height 113 :width normal))))
 '(cursor ((t (:background "gold1")))))
