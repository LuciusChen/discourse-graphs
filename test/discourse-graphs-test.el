;;; discourse-graphs-test.el --- Query builder regression tests -*- lexical-binding: t; -*-

(require 'ert)
(require 'cl-lib)
(require 'discourse-graphs)

(ert-deftest dg-query-builder-reuses-selected-title ()
  "Selecting a node supplies the title for every subsequent redraw."
  (save-window-excursion
    (with-temp-buffer
      (switch-to-buffer (current-buffer))
      (use-local-map dg-mode-map)
      (let ((reads 0)
            (completing-read-function (lambda (_ candidates &rest _) (caar candidates))))
        (cl-letf (((symbol-function 'dg--db) #'ignore)
                  ((symbol-function 'sqlite-select)
                   (lambda (&rest _) (cl-incf reads) '(("42" "question" "Why?")))))
          (execute-kbd-macro (kbd "C-c d d Q n d q C-g"))
          (should (equal (dg--qb-build-params) ":id \"42\" :direction outgoing"))
          (should (equal (dg--qb-status-line) "Query Builder [Why?]"))
          (should (= reads 1))
          (with-temp-buffer
            (should (equal (dg--qb-build-params) ":direction both")))
          (execute-kbd-macro (kbd "C-c d d Q c q C-g"))
          (should (equal (dg--qb-status-line) "Query Builder"))
          (should (equal (dg--qb-build-params) ":direction both")))))))

(ert-deftest dg-query-builder-inserts-from-source-buffer ()
  "Save the source query without clearing a draft in the destination."
  (with-temp-buffer
    (let ((destination (current-buffer)))
      (setq dg--qb-direction 'incoming)
      (with-temp-buffer
        (setq dg--qb-node '("42" . "Why?") dg--qb-direction 'outgoing)
        (cl-letf (((symbol-function 'dg--synthesis-goto-heading)
                   (lambda (_) (set-buffer destination)))
                  ((symbol-function 'org-update-dblock) #'ignore)
                  ((symbol-function 'save-buffer) #'ignore))
          (save-current-buffer (dg--qb-insert)))
        (should (equal (dg--qb-build-params) ":direction both")))
      (should (equal dg--qb-direction 'incoming))
      (should (string-prefix-p
               "** Query: Why?\n#+BEGIN: dg-query :id \"42\" :direction outgoing\n"
               (buffer-string))))))

;;; discourse-graphs-test.el ends here
