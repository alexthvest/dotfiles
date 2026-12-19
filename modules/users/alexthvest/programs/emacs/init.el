;;; init.el -*- lexical-binding: t; -*-

(require 'no-littering)
(no-littering-theme-backups)

(setq custom-file (no-littering-expand-etc-file-name "custom.el"))
(make-directory no-littering-etc-directory t)
(load custom-file 'noerror 'nomessage)

(setq use-short-answers t
      visible-bell nil
      ring-bell-function #'ignore)
(setq-default indent-tabs-mode nil)

(load-theme 'doom-ayu-dark t)
(set-face-attribute 'default nil :family "JetBrains Mono" :height 200)

(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

(save-place-mode 1)
(savehist-mode 1)

(require 'vertico)
(vertico-mode 1)

(require 'corfu)
(setq corfu-auto t)
(global-corfu-mode 1)

(require 'clojure-mode)
(require 'cider)

(tramp-enable-distrobox-method)

(add-hook 'clojure-mode-hook #'eglot-ensure)
