;;; _vterm.el --- Standalone terminal launcher -*- lexical-binding: t; -*-

(require 'vterm)

;; Consume everything after "--" as the terminal command, including switches.
(let* ((args (cdr command-line-args-left))
       (vterm-shell (if args
                        (mapconcat #'shell-quote-argument args " ")
                      vterm-shell)))
  (setq command-line-args-left nil)
  (let ((terminal (vterm)))
    (add-hook 'vterm-exit-functions
              (lambda (buffer _event)
                (when (eq buffer terminal)
                  (save-buffers-kill-emacs))))))
