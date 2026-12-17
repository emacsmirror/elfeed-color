;;; elfeed-color.el --- Make tag faces for Elfeed  -*- lexical-binding: t  -*-

;; Copyright (C) 2026  Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com> <erica@Abeille>
;; Package-Requires: ((emacs "29.1") (elfeed "20261114.2045"))
;; Keywords: convenience
;; URL: https://codeberg.org/ZeniesQis/
;; Version: 7
;; SPDX-License-Identifier: GPL-3.0-or-later
;; separator: -

;; This program is free software; you can redistribute it and/or
;; modify it under the terms of the GNU General Public License as
;; published by the Free Software Foundation, either version 3 of
;; the License, or (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.
;; If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; This entirely for convenience and readability.
;;
;; Two ways to make setting tag face colors in Elfeed easier.
;; The first is a macro to do the defface and the push to elfeed-search-face-alist.
;;
;; The second function takes a list of cons, each with a tag and color.
;; It then writes a list of the macro calls to a temp buffer and
;; evaluates it.

;; (require 'elfeed-color)
;;
;; (elfeed-color-mk-tag-face 'Emacs "#5588BB")
;;
;; (elfeed-color-mk-tag-faces
;;  '((Daily .        "#4466BB")
;;    (Articles .    "#448888")
;;    (Emacs .     "#5588BB")
;;    (Linux .        "#00AA77")
;;    (News .       "#0088AA")))
;; ;;
;; ;;; Code:

(require 'elfeed)

(defmacro elfeed-color-mk-tag-face (tag color)
  "Provide a TAG name and COLOR to highlight your Elfeed entries.
TAG should be the elfeed tag symbol and color is an RGB color string."
  (let* ((face-name (intern (format "elfeed-tag-face-%s" tag)))
         (doc-string
          (format
           "This is a custom font face for the %s tag in Elfeed." tag )))
    `(progn
       (defface ,face-name
         (list (list t (list :foreground ,color)))
         ,doc-string
         :group 'elfeed)

       (push (list ',tag ',face-name)
             elfeed-search-face-alist))))

(defun elfeed-color-mk-tag-faces (tag-colors)
  "Given a list of TAG-COLORS cons, create elfeed tag faces.
The list should be pairs of cons with the elfeed tag symbol and
the #RGB color code as a string."
  (with-current-buffer (get-buffer-create "*temp*")
    (insert
     (mapconcat (lambda (tc)
                  (format "(elfeed-color-mk-tag-face %s \"%s\")" (car tc) (cdr tc)))
                tag-colors "\n"))
    (eval-buffer))
  (kill-buffer "*temp*"))

(defun elfeed-color-mk-tag-faces (tag-colors)
  "Given a list of TAG-COLORS cons, create elfeed tag faces.
The list should be pairs of cons with the elfeed tag symbol and
the #RGB color code as a string."
  (eval
   (read
    (concat "(progn "
            (mapconcat
             (lambda (tc)
               (format "(elfeed-color-mk-tag-face %s \"%s\")" (car tc) (cdr tc)))
             tag-colors "\n")
            ")"))))


(provide 'elfeed-color)
;;; elfeed-color.el ends here.
