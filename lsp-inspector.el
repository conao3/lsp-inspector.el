;;; lsp-inspector.el --- Open the vowls LSP inspector  -*- lexical-binding: t; -*-

;; Copyright (C) 2020  Naoya Yamashita

;; Author: Naoya Yamashita <conao3@gmail.com>
;; Version: 0.0.1
;; Keywords: convenience
;; Package-Requires: ((emacs "26.1"))
;; URL: https://github.com/conao3/lsp-inspector.el

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;; Provide convenient entry points to the LSP traffic inspector in vowls.
;; Vowls is loaded on demand; this package does not record traffic on its own.


;;; Code:

(defgroup lsp-inspector nil
  "Entry points to the vowls LSP traffic inspector."
  :prefix "lsp-inspector-"
  :group 'tools
  :link '(url-link :tag "GitHub" "https://github.com/conao3/lsp-inspector.el"))

(defun lsp-inspector--vowls-command (command)
  "Return COMMAND after loading the optional vowls inspector if needed."
  (unless (commandp command)
    (require 'vowls nil t)
    (unless (commandp command)
      (require 'vowls-inspector nil t)))
  (unless (commandp command)
    (user-error "Install or update vowls to use %s" command))
  command)

;;;###autoload
(defun lsp-inspector ()
  "Open the vowls LSP traffic inspector."
  (interactive)
  (let ((command (lsp-inspector--vowls-command 'vowls-inspector)))
    (if (called-interactively-p 'any)
        (call-interactively command)
      (funcall command))))

;;;###autoload
(defun lsp-inspector-record-mode (&optional arg)
  "Toggle recording of vowls LSP traffic.
Interactively, with a prefix ARG, enable recording if ARG is positive
and disable it otherwise.  In Lisp, ARG is passed through to
`vowls-inspector-record-mode' unchanged."
  (interactive)
  (let ((command (lsp-inspector--vowls-command
                  'vowls-inspector-record-mode)))
    (if (called-interactively-p 'any)
        (call-interactively command)
      (funcall command arg))))

(provide 'lsp-inspector)

;; Local Variables:
;; indent-tabs-mode: nil
;; End:

;;; lsp-inspector.el ends here
