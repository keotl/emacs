;;; nim.el --- -*- lexical-binding: t; -*-

;; Vendored nim-mode (patched nim-mode-forward-token infinite loop).
(use-package epc :ensure t :defer t)
(use-package commenter :ensure t :defer t)
(load (concat (file-name-directory load-file-name) "../vendor/nim-mode/nim-mode-autoloads.el"))

(use-package nim-mode
  :hook (
         (nim-mode . eglot-ensure)
         (nim-mode . (lambda ()
                  (setq-local eglot-workspace-configuration
                              '(:nim (:useNimCheck t)))))
         )
  )

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(nim-mode . ("nimlangserver" "--stdio")))
(add-to-list 'eglot-server-programs
               '(nimscript-mode . ("nimlangserver" "--stdio")))
  )

;; Example .dir-locals.el entry: ((nim-mode . ((nim-indent-offset . 2))))
(defun nimpretty-buffer ()
  "Format the current buffer with nimpretty using `nim-indent-offset'.
Formats a temp copy so unsaved changes are kept and point is preserved."
  (interactive)
  (unless (executable-find "nimpretty")
    (user-error "nimpretty not found in PATH"))
  (let ((indent-arg (format "--indent:%d" nim-indent-offset))
        (tmp (make-temp-file "nimpretty" nil ".nim"))
        (buf (current-buffer)))
    (unwind-protect
        (progn
          (write-region nil nil tmp nil 'silent)
          (with-temp-buffer
            (if (zerop (call-process "nimpretty" nil t nil
                                     indent-arg "--maxLineLen:100" tmp))
                (let ((out (current-buffer)))
                  (erase-buffer)
                  (insert-file-contents tmp)
                  (with-current-buffer buf
                    (replace-buffer-contents out))
                  (message "nimpretty: formatted"))
              (error "nimpretty failed: %s" (string-trim (buffer-string))))))
      (delete-file tmp))))

(defun nim-mode-keybindings ()
  (evil-local-set-key 'normal (kbd "SPC m f") 'nimpretty-buffer))

(add-hook 'nim-mode-hook 'nim-mode-keybindings)
