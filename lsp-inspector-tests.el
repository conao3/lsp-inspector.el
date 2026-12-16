;;; lsp-inspector-tests.el --- Test definitions for lsp-inspector  -*- lexical-binding: t; -*-

;; Copyright (C) 2019  Naoya Yamashita

;; Author: Naoya Yamashita <conao3@gmail.com>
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

;; Test definitions for `lsp-inspector'.


;;; Code:

(require 'cl-lib)
(require 'ert)
(require 'lsp-inspector)


(defmacro lsp-inspector-tests--with-vowls-loader (loader &rest body)
  "Run BODY with LOADER substituting only for requires of vowls features."
  (declare (indent 1))
  (let ((original (make-symbol "original-require"))
        (mock (make-symbol "mock-require")))
    `(let ((,original (symbol-function 'require))
           (,mock ,loader))
       (cl-letf (((symbol-function 'require)
                  (lambda (feature &optional filename noerror)
                    (funcall (if (memq feature '(vowls vowls-inspector))
                                 ,mock ,original)
                             feature filename noerror))))
         ,@body))))

(ert-deftest lsp-inspector-test-lazy-loads-vowls ()
  (let ((loads nil)
        (caller (current-buffer)))
    (cl-letf (((symbol-function 'vowls-inspector) nil))
      (lsp-inspector-tests--with-vowls-loader
          (lambda (feature _filename noerror)
            (should noerror)
            (push feature loads)
            (should (eq feature 'vowls))
            (fset 'vowls-inspector
                  (lambda ()
                    (interactive)
                    (current-buffer))))
        (should (eq (lsp-inspector) caller))
        (should (eq (lsp-inspector) caller))
        (should (equal loads '(vowls)))))))

(ert-deftest lsp-inspector-test-loads-separate-inspector ()
  (let ((loads nil))
    (cl-letf (((symbol-function 'vowls-inspector) nil))
      (lsp-inspector-tests--with-vowls-loader
          (lambda (feature _filename noerror)
            (should noerror)
            (push feature loads)
            (when (eq feature 'vowls-inspector)
              (fset 'vowls-inspector
                    (lambda () (interactive) 'opened))))
        (should (eq (lsp-inspector) 'opened))
        (should (equal (nreverse loads) '(vowls vowls-inspector)))))))

(ert-deftest lsp-inspector-test-forwards-interactive-prefix ()
  (let ((current-prefix-arg '(4)))
    (cl-letf (((symbol-function 'vowls-inspector)
               (lambda (&optional arg)
                 (interactive "P")
                 arg)))
      (lsp-inspector-tests--with-vowls-loader
          (lambda (&rest _) (ert-fail "Unexpected package load"))
        (should (equal (call-interactively #'lsp-inspector) '(4)))
        (should-not (lsp-inspector))))))

(ert-deftest lsp-inspector-test-record-mode-forwards-interactive-arguments ()
  (let ((current-prefix-arg nil))
    (cl-letf (((symbol-function 'vowls-inspector-record-mode)
               (lambda (arg)
                 (interactive
                  (list (if current-prefix-arg
                            (prefix-numeric-value current-prefix-arg)
                          'toggle)))
                 arg)))
      (should (eq (call-interactively #'lsp-inspector-record-mode) 'toggle))
      (let ((current-prefix-arg '(4)))
        (should (= (call-interactively #'lsp-inspector-record-mode) 4)))
      (let ((current-prefix-arg -1))
        (should (= (call-interactively #'lsp-inspector-record-mode) -1))))))

(ert-deftest lsp-inspector-test-record-mode-forwards-lisp-arguments ()
  (cl-letf (((symbol-function 'vowls-inspector-record-mode)
             (lambda (arg) (interactive "p") arg)))
    (should-not (lsp-inspector-record-mode))
    (should (= (lsp-inspector-record-mode 1) 1))
    (should (= (lsp-inspector-record-mode 0) 0))
    (should (eq (lsp-inspector-record-mode 'toggle) 'toggle))))

(ert-deftest lsp-inspector-test-missing-inspector-reports-what-to-install ()
  (cl-letf (((symbol-function 'vowls-inspector) nil)
            ((symbol-function 'vowls-inspector-record-mode) nil))
    (lsp-inspector-tests--with-vowls-loader
        (lambda (feature _filename noerror)
          (should noerror)
          ;; Simulate the core package being present without the inspector.
          (and (eq feature 'vowls) 'vowls))
      (should (equal
               (should-error (lsp-inspector) :type 'user-error)
               '(user-error "Install or update vowls to use vowls-inspector")))
      (should (equal
               (should-error (lsp-inspector-record-mode) :type 'user-error)
               '(user-error
                 "Install or update vowls to use vowls-inspector-record-mode"))))))

(ert-deftest lsp-inspector-test-preserves-upstream-errors ()
  (cl-letf (((symbol-function 'vowls-inspector)
             (lambda () (interactive) (user-error "No active LSP session"))))
    (should (equal (should-error (call-interactively #'lsp-inspector)
                                 :type 'user-error)
                   '(user-error "No active LSP session")))))

(provide 'lsp-inspector-tests)

;; Local Variables:
;; indent-tabs-mode: nil
;; End:

;;; lsp-inspector-tests.el ends here
