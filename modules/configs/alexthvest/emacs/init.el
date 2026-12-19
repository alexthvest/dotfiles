;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;; The Nix wrapper supplies packages and their autoloads.
(require 'use-package)

(use-package no-littering
  :demand t
  :config
  (no-littering-theme-backups)
  (setq custom-file (no-littering-expand-etc-file-name "custom.el"))
  (make-directory no-littering-etc-directory t)
  (load custom-file 'noerror 'nomessage))

(setq ring-bell-function #'ignore
      visible-bell nil)

(setq use-dialog-box nil
      use-short-answers t)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)

(set-face-attribute 'default nil :family "JetBrainsMono Nerd Font" :height 170)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(setq-default indent-tabs-mode nil)
(show-paren-mode 1)
(savehist-mode 1)

(use-package doom-themes
  :config
  (load-theme 'doom-ayu-dark t))

(use-package vterm
  :bind ("C-c t" . vterm))

(with-eval-after-load 'tramp
  (tramp-enable-method "distrobox"))

(use-package clojure-mode)

(use-package cider
  :bind ("C-c r" . cider-connect-clj))

(use-package vertico
  :config (vertico-mode 1))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 1)
  :hook (prog-mode . corfu-mode))

(use-package eglot
  :hook (clojure-mode . eglot-ensure))

(use-package magit
  :bind (("C-x g" . magit-status)
         ("C-c l" . magit-log-buffer-file)))
