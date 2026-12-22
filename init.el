;; -*- lexical-binding: t; -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(visual-line-mode 1)

(setq display-line-numbers-type 'relative)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(setq python-shell-interpreter "uv"
      python-shell-interpreter-args "run python")

(set-face-attribute 'default nil :family "VictorMono Nerd Font" :height 120)

(use-package evil
  :ensure t
  :init
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-undo-system 'undo-fu)
  :config (evil-mode 1))
(use-package undo-fu
  :ensure t)
(use-package evil-collection
  :after evil
  :ensure t
  :init
  ;; temp fix for upstream breaking change
  (setq evil-collection-binding-overrides
    '((repl-submit        :state (normal insert))
      (repl-newline       :state nil)))
  :config (evil-collection-init))
(use-package evil-surround
  :ensure t
  :config
  (global-evil-surround-mode 1))

;; fuzzy finding and friends
(use-package vertico
  :ensure t
  :config (vertico-mode 1))
(use-package vertico-directory   ; comes with vertico; doom-style file prompt
  :after vertico
  :bind (:map vertico-map
         ("RET"   . vertico-directory-enter)        ; enter a folder, or open a file
         ("DEL"   . vertico-directory-delete-char)  ; backspace after a / deletes the whole folder
         ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy)) ; clean up path when you type ~/ or /
(use-package orderless
  :ensure t
  :custom (completion-styles '(orderless basic)))
(use-package marginalia
  :ensure t
  :config (marginalia-mode 1))
(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)
  (corfu-cycle t)                       
  (corfu-preselect 'prompt)             
  (corfu-popupinfo-delay '(0.5 . 0.2))  
  :config
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1)
  (evil-define-key 'insert corfu-map
    (kbd "TAB")     #'corfu-next
    [tab]           #'corfu-next
    (kbd "S-TAB")   #'corfu-previous
    [backtab]       #'corfu-previous
    (kbd "C-d")     #'corfu-popupinfo-scroll-up    
    (kbd "C-u")     #'corfu-popupinfo-scroll-down) 
    (let ((accept `(menu-item "" corfu-insert :filter ,(lambda (cmd) (when (>= corfu--index 0) cmd)))))
	(keymap-set corfu-map "RET" accept)
	(keymap-set corfu-map "<return>" accept)))
(use-package consult
  :ensure t)
(which-key-mode 1)

(use-package embark-consult
  :ensure t)
(use-package embark
  :bind ("C-." . embark-act))

;; dev stuff
(setopt treesit-enabled-modes t)        ; use the -ts- modes whenever possible
(setq treesit-font-lock-level 4)      ; most detailed highlighting
(use-package eldoc-box
  :ensure t
  :hook (eglot-managed-mode . eldoc-box-hover-mode)) ; or eldoc-box-hover-at-point-mode
(use-package magit
  :ensure t)
(use-package ghostel
  :ensure t)
(use-package diff-hl
    :ensure t
    :hook ((prog-mode . diff-hl-mode)
           (dired-mode . diff-hl-dired-mode)           
           (magit-pre-refresh . diff-hl-magit-pre-refresh)
           (magit-post-refresh . diff-hl-magit-post-refresh))
    :custom
    (diff-hl-draw-borders nil)            
    :config
    (diff-hl-flydiff-mode 1)             
    (unless (display-graphic-p)
      (diff-hl-margin-mode 1)))
(use-package pyvenv
  :ensure t
  :config
  (pyvenv-mode 1)
  (setq pyvenv-tracking-mode 1))


;; org mode stuff
(use-package org-roam
  :ensure t
  :custom
  (org-roam-directory (file-truename "~/org/roam"))  ; subfolder, so ~/org's other files stay out of the database
  (org-roam-completion-everywhere t)                 ; complete note titles while typing
  (org-hide-emphasis-markers t)       ; Hide *bold*, /italic/, =code= symbols
  (org-pretty-entities t)             ; Render \alpha, \to, etc. as UTF-8 symbols
  (org-startup-indented t)            ; Visually indent text under headings
  (org-startup-with-inline-images t)  ; Show linked images automatically
  (org-image-actual-width '(400))    ; Prevent huge images from filling the screen
  :config
  (make-directory org-roam-directory t)
  (org-roam-db-autosync-mode 1))                     ; keep the link database up to date

(use-package org-modern
  :ensure t
  :hook
  (org-mode . org-modern-mode)
  (org-agenda-finalize . org-modern-agenda))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)            ; Reveal [[org-roam]] link syntax on hover
  (org-appear-autosubmarkers t))

(setq org-directory "~/org")
(setq org-agenda-files (list (expand-file-name "inbox.org" org-directory))
      org-default-notes-file (expand-file-name "inbox.org" org-directory))
(setq org-capture-templates
      '(("r" "Research" entry
         (file+headline org-default-notes-file "Research")
         "* TODO Look into %?\n  :PROPERTIES:\n  :CREATED: %U\n  :END:")
        ("s" "Scheduled / Deadline" entry
         (file+headline org-default-notes-file "Tasks")
         "* TODO %?\n  SCHEDULED: %^t\n  :PROPERTIES:\n  :CREATED: %U\n  :END:")
        ("n" "Quick Note / Idea" entry
         (file+headline org-default-notes-file "Notes")
         "* %? :note:\n  %U\n  %a")))
(setq org-roam-capture-templates
      '(("d" "default" plain "%?"
         :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n\n")
         :unnarrowed t)
        ("l" "lecture" plain
         "* Course: %^{Course|CS-3600|MATH-3012}\n* Date: %U\n\n"
         :target (file+head "lectures/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :lecture:\n\n")
         :unnarrowed t)))

;; extras
(use-package mixtape
  :ensure t
  :vc (:url "https://github.com/Seudonym/mixtape" :rev :newest)
  :bind-keymap ("C-c m" . mixtape-command-map)
  :config
  (setq mixtape-client-id "5f5d11e99a3b4e09b59a17eb535fb291")
  :hook (after-init . mixtape-mode-line-mode))

;; cosmetics
(use-package doom-themes
  :ensure t
  :custom
  (doom-themes-enable-bold t)   ; if nil, bold is universally disabled
  (doom-themes-enable-italic t) ; if nil, italics is universally disabled
  :config
  (load-theme 'doom-one t)
  (doom-themes-org-config))
(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1))
;; keybinds
;; leader keys: SPC in normal/visual mode, M-SPC everywhere else (insert mode etc.)
(recentf-mode 1) ; remember recent files, for SPC f r

(use-package general
  :ensure t
  :after evil
  :config
  (general-create-definer my/leader
    :states '(normal visual motion emacs insert)
    :keymaps 'override          ; wins over keys that dired, magit etc. bind themselves
    :prefix "SPC"
    :global-prefix "M-SPC")

  (my/leader
    "."  '(find-file :which-key "find file")

    "f"  '(:ignore t :which-key "file")
    "ff" '(consult-fd :which-key "find file in project")
    "fg" '(consult-ripgrep :which-key "grep project")
    "fr" '(consult-recent-file :which-key "recent files")
    "fb" '(consult-line :which-key "search buffer")
    "fs" '(consult-imenu :which-key "find symbol")

    "b"  '(:ignore t :which-key "buffer")
    "bb" '(consult-buffer :which-key "switch buffer")
    "bd" '(kill-current-buffer :which-key "delete buffer")
    "bn" '(next-buffer :which-key "next buffer")
    "bp" '(previous-buffer :which-key "previous buffer")

    "m"  '(mixtape-command-map :which-key "mixtape")

    "w"  '(:keymap evil-window-map :which-key "window") ; same keys as C-w

    "p"  '(:keymap project-prefix-map :which-key "project") ; same keys as C-x p

    "g"  '(:ignore t :which-key "git")
    "gg" '(magit-status :which-key "magit")

    "o"  '(:ignore t :which-key "org")
    "oa" '(org-agenda :which-key "org agenda")
    "oc" '(org-capture :which-key "org capture")
    "on"  '(:ignore t :which-key "org node")
    "onf" '(org-roam-node-find :which-key "find or create note")
    "oni" '(org-roam-node-insert :which-key "insert link to note")
    "onl" '(org-roam-buffer-toggle :which-key "backlinks panel")
    "onc" '(org-roam-capture :which-key "org roam capture")
    "ond" '(org-roam-dailies-goto-today :which-key "today's journal")

    "t" '(ghostel :which-key "eshell")

    "h"  '(:keymap help-map :which-key "help") ; same keys as C-h

    "q"  '(:ignore t :which-key "quit")
    "qq" '(save-buffers-kill-terminal :which-key "close window")
    "qr" '(restart-emacs :which-key "restart emacs")))


(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

