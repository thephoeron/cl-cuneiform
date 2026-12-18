;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM; Base: 10 -*-
;;;; file: utils.lisp

;;;; Copyright (c) 2014--2015, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-cuneiform)

;; From Common Lisp Cookbook.  Need to find an optimized implementation of this.
(defun replace-all (string part replacement &key (test #'char-equal))
  "Return a new string in which every occurrence of PART in STRING is
replaced with REPLACEMENT.  Occurrences are found from left to right and do
not overlap.  TEST compares an element of PART with a character of STRING;
the default, CHAR-EQUAL, ignores case.  PART is a non-empty sequence of
characters: an empty PART signals an error, because it occurs everywhere."
  (check-type string string)
  (check-type part sequence)
  (check-type replacement string)
  (when (zerop (length part))
    (error "REPLACE-ALL: PART is empty, so it has no occurrences to replace in ~S." string))
  ;; The element type is given because an implementation may default to a
  ;; narrower one than CHARACTER.
  (with-output-to-string (out nil :element-type 'character)
    (loop with part-length = (length part)
          for old-pos = 0 then (+ pos part-length)
          for pos = (search part string
                            :start2 old-pos
                            :test test)
          do (write-string string out
                           :start old-pos
                           :end (or pos (length string)))
          when pos do (write-string replacement out)
          while pos)))

(defun slurp-file (path)
  "Return the contents of the file PATH, read as UTF-8, as a string."
  (uiop:read-file-string path))

;; EOF
