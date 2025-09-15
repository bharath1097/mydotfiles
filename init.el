(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Use (font-family-list) to see the list of font families available
;; (add-to-list 'default-frame-alist
;;              '(font . "Hack-9"))

(require 'package)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(prefer-coding-system 'utf-8)
(setq custom-file "~/.emacs.d/emacs-custom.el")
(load custom-file)
(desktop-save-mode 1)
(server-start)
(add-to-list 'load-path "~/.emacs.d/elisp/")

(require 'smartparens-config)
(show-paren-mode t)

(setenv "PAGER" "cat")

;; whitespace related config
(require 'whitespace)
(setq whitespace-style '(face tabs empty trailing lines-tail))
(column-number-mode +1)
(global-whitespace-mode +1)

(global-set-key (kbd "C-x a") 'ace-window)
(setq aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))

;;; SQL mode customizations.
(setq sql-mysql-options '("--prompt=mysql> "))

;; sql-mode customizations
(add-hook 'sql-mode-hook
          (lambda ()
            (setq-local indent-tabs-mode nil)))

;; lisp mode hook
(defun my-lisp-coding-hook ()
  "My  Lisp programming hook."
  (smartparens-strict-mode +1)
  (setq-local indent-tabs-mode nil)
  (flyspell-prog-mode)
  (add-hook 'after-save-hook 'check-parens nil t))

(add-hook 'emacs-lisp-mode-hook 'my-lisp-coding-hook)
(add-hook 'scheme-mode-hook 'my-lisp-coding-hook)
;; c/c++ mode
(add-hook 'c-mode-hook
          (lambda ()
            (smartparens-mode +1)
            (setq-local indent-tabs-mode nil)))
(add-hook 'c++-mode-hook
          (lambda ()
            (smartparens-mode +1)
            (setq-local indent-tabs-mode nil)))

(defun my-inferior-python-mode-hook ()
  "My inferior python mode hook."
  ;;(local-unset-key (kbd "TAB"))
  (setq indent-tabs-mode nil)
  (setq tab-width 4))

(defun my-python-mode-hook ()
  "My inferior python mode hook."
  ;;(local-unset-key (kbd "TAB"))
  (setq indent-tabs-mode nil)
  (setq tab-width 4)
  (smartparens-mode +1))

(add-to-list 'auto-mode-alist '("\\.pyx\\'" . python-mode))
(add-hook 'inferior-python-mode-hook 'my-inferior-python-mode-hook)
(add-hook 'python-mode-hook 'my-python-mode-hook)

;; some utility functions
(defun copy-matches-re (match-group re)
  "Find all matches to regexp RE in the current buffer
putting the matching lines in a buffer named *matching*"
  (interactive "P\nsRegexp to match: ")
  (let ((result-buffer (get-buffer-create "*matching*")))
    (with-current-buffer result-buffer
      (erase-buffer))
    (save-match-data
      (save-excursion
        (goto-char (point-min))
        (while (re-search-forward re nil t)
          (princ (match-string (if match-group match-group 0))
                 result-buffer)
          (terpri result-buffer))))
    (pop-to-buffer result-buffer)))

(defun copy-lines-matching-re (re)
  "find all lines matching the regexp RE in the current buffer
putting the matching lines in a buffer named *matching*"
  (interactive "sRegexp to match: ")
  (let ((result-buffer (get-buffer-create "*matching*")))
    (with-current-buffer result-buffer
      (erase-buffer))
    (save-match-data
      (save-excursion
        (goto-char (point-min))
        (while (re-search-forward re nil t)
          (princ (buffer-substring-no-properties (line-beginning-position)
                                                 (line-beginning-position 2))
                 result-buffer))))
    (pop-to-buffer result-buffer)))

(defun dos2unix (buffer)
  "Convert BUFFER from dos to unix format."
  (interactive "*b")
  (save-excursion
    (goto-char (point-min))
    (while (search-forward (string ?\C-m) nil t)
      (replace-match (string ?\C-j) nil t))))

(defun newline-previous ()
  "Insert a blank line above the cursor and move the cursor up one line."
  (interactive)
  (beginning-of-line)
  (newline)
  (forward-line -1)
  (indent-according-to-mode))

;; From https://github.com/defunkt/textmate.el
(defun newline-next ()
  "Insert an indented newline after the current line and move the point to it."
  (interactive)
  (end-of-line)
  (newline-and-indent))

(global-set-key "\M-n" 'newline-next)
(global-set-key "\M-p" 'newline-previous)

(defun clean-up-buffer-or-region ()
  "Untabify, indent and delete trailing whitespace from buffer or region."
  (interactive)
  (save-excursion
    (unless (region-active-p)
      (mark-whole-buffer))
    (untabify (region-beginning) (region-end))
    (indent-region (region-beginning) (region-end))
    (save-restriction
      (narrow-to-region (region-beginning) (region-end))
      (delete-trailing-whitespace))))

(global-set-key (kbd "C-c n") 'clean-up-buffer-or-region)

(defun copy-full-path-to-kill-ring ()
  "Copy buffer's full path to kill ring."
  (interactive)
  (when buffer-file-name
    (kill-new (file-truename buffer-file-name))))

(add-hook 'before-save-hook 'delete-trailing-whitespace)

(defun duplicate-line ()
  (interactive)
  (move-beginning-of-line 1)
  (kill-line)
  (yank)
  (open-line 1)
  (forward-line 1)
  (yank)
  )

(global-set-key (kbd "C-c d") 'duplicate-line)

;; Vundo
(setq vundo-glyph-alist vundo-unicode-symbols)
;; (set-face-attribute 'vundo-default nil :family "Unifont")


;; aligns annotation to the right hand side
(setq company-tooltip-align-annotations t)

(require 'projectile)
(define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)

(defun my-js-coding-hook ()
  "My Javascript programming hook."
  (smartparens-mode +1)
  (setq-local indent-tabs-mode nil)
  (flyspell-prog-mode))

(add-hook 'js-mode-hook 'my-js-coding-hook)


;; Ivy and Counsel
(ivy-mode)
(setq ivy-use-virtual-buffers t)
(setq enable-recursive-minibuffers t)
;; enable this if you want `swiper' to use it
;; (setq search-default-mode #'char-fold-to-regexp)
(global-set-key "\C-s" 'swiper)
(global-set-key (kbd "C-c C-r") 'ivy-resume)
(global-set-key (kbd "<f6>") 'ivy-resume)
(counsel-mode)
