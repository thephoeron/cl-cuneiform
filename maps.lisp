;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM; Base: 10 -*-
;;;; file: maps.lisp

;;;; Copyright (c) 2014--2015, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-cuneiform)

(defmacro data-file-form (name)
  "Expand into the form in the data file NAME, which lies beside this source
file.  The file is read when this macro is expanded, as UTF-8 and with the
standard reader settings, whatever the implementation's defaults and the
user's settings are."
  (uiop:safe-read-file-form
   (merge-pathnames name (or *compile-file-truename* *load-truename*))))

(defparameter *cuneiform-signs* (make-hash-table :test 'equalp :size 1000)
  "The cuneiform signs.  A hash table from a sign's name, a string such as
\"a-times-gan2-tenu\", to a property list: :ASCII and :LATIN, its
transliterations, and :CHAR, its Unicode code point.  Names are looked up
without regard to case.")

(let ((cuneiform-plist (data-file-form "cuneiform-plist.lisp-expr")))
  (loop for (sign . plist) in cuneiform-plist
        do (setf (gethash sign *cuneiform-signs*) plist)))

(defparameter *sign-readings* (make-hash-table :test 'equalp :size 10000)
  "The readings of cuneiform signs.  A hash table from a reading, a string
such as \"a2\", to a property list: :ASCII and :LATIN, its transliterations,
and :SIGNS, a list of names in *CUNEIFORM-SIGNS* of the signs that write it.
Readings are looked up without regard to case.")

(let ((sign-readings-plist (data-file-form "sign-readings-plist.lisp-expr")))
  (loop for (reading . plist) in sign-readings-plist
        do (setf (gethash reading *sign-readings*) plist)))

(defun sign-character (reading sign &optional (limit char-code-limit))
  "Return the character of the sign named SIGN, which writes READING.
Signal an error if SIGN is not in *CUNEIFORM-SIGNS*, or if this Lisp has no
character for its code point.  A Lisp with 16-bit characters has none for
any cuneiform sign: its CHAR-CODE-LIMIT, passed as LIMIT, is 65536, and
cuneiform starts at U+12000."
  (let ((code (getf (gethash sign *cuneiform-signs*) :char)))
    (cond ((null code)
           (error "The reading ~S names the sign ~S, which is not in *CUNEIFORM-SIGNS*."
                  reading sign))
          ((and (< code limit) (code-char code)))
          (t
           (error "This Lisp has no character for U+~X, the sign ~S: its CHAR-CODE-LIMIT is ~D."
                  code sign limit)))))

(defun get-sign-for-reading (sign-reading)
  "Return a fresh list of the Unicode cuneiform characters that write
SIGN-READING, a string such as \"a2\", compared without regard to case.
Return NIL for anything that is not a reading in *SIGN-READINGS*.  Signal an
error on a Lisp whose characters cannot represent cuneiform signs, those
with a CHAR-CODE-LIMIT of 65536."
  (let* ((r-plist (gethash sign-reading *sign-readings*))
         (signlist (getf r-plist :signs)))
    (loop for sign in signlist
          collect (sign-character sign-reading sign))))

;; EOF
