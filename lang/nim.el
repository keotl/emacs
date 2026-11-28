;;; nim.el --- -*- lexical-binding: t; -*-

(use-package nim-mode
  :ensure t
  :hook (
         (nim-mode . eglot-ensure)
         )
  )

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(nim-mode . ("nimlangserver" "--stdio")))
(add-to-list 'eglot-server-programs
               '(nimscript-mode . ("nimlangserver" "--stdio")))
  )

(defun nimpretty-buffer ()
  "Format the current buffer with nimpretty.
Formats a temp copy so unsaved changes are kept and point is preserved."
  (interactive)
  (unless (executable-find "nimpretty")
    (user-error "nimpretty not found in PATH"))
  (let ((tmp (make-temp-file "nimpretty" nil ".nim"))
        (buf (current-buffer)))
    (unwind-protect
        (progn
          (write-region nil nil tmp nil 'silent)
          (with-temp-buffer
            (if (zerop (call-process "nimpretty" nil t nil tmp))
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
