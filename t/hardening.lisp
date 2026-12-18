;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM-TEST; Base: 10 -*-
;;;; file: t/hardening.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package #:cl-cuneiform-test)

;;; REPLACE-ALL

(deftest replace-all-refuses-an-empty-part
    (:suite hardening :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "REPLACE-ALL signals an error for an empty part, whatever the string and replacement; 1.0.0 never returned")
  (with-factors ((string (string-of :alphabet "ab" :max-length 6))
                 (replacement (string-of :alphabet "xy" :max-length 3))
                 (part (one-of (list "" '() (vector)))))
    (expect-signals error (cuneiform:replace-all string part replacement))))

(deftest replace-all-checks-its-arguments
    (:suite hardening
     :claim "REPLACE-ALL signals a TYPE-ERROR for a string, part or replacement of the wrong type")
  (dolist (not-a-string (list nil 42 'abc #\a '(#\a #\b) #p"abc"))
    (expect-signals type-error (cuneiform:replace-all not-a-string "a" "b")
                    :description (format nil "the string ~S" not-a-string))
    (expect-signals type-error (cuneiform:replace-all "abc" "a" not-a-string)
                    :description (format nil "the replacement ~S" not-a-string)))
  (dolist (not-a-sequence (list 42 'abc #\a 1.5))
    (expect-signals type-error (cuneiform:replace-all "abc" not-a-sequence "b")
                    :description (format nil "the part ~S" not-a-sequence))))

(deftest replace-all-accepts-every-kind-of-string
    (:suite hardening
     :claim "REPLACE-ALL takes strings with fill pointers, adjustable and displaced strings and base strings, reads only their active part, and returns a string that can hold any character")
  (let ((with-fill-pointer (make-array 6 :element-type 'character :initial-contents "abcabc"
                                         :fill-pointer 3))
        (adjustable (make-array 3 :element-type 'character :initial-contents "abc" :adjustable t))
        (displaced (make-array 3 :element-type 'character
                                 :displaced-to (copy-seq "xxabcxx") :displaced-index-offset 2))
        (base (coerce "abc" 'base-string)))
    (expect-equal "aXc" (cuneiform:replace-all with-fill-pointer "b" "X")
                  :description "a string with a fill pointer: the part beyond it is not read")
    (expect-equal "aXc" (cuneiform:replace-all adjustable "b" "X") :description "an adjustable string")
    (expect-equal "aXc" (cuneiform:replace-all displaced "b" "X") :description "a displaced string")
    (expect-equal "aXc" (cuneiform:replace-all base (coerce "b" 'base-string) (coerce "X" 'base-string))
                  :description "base strings")
    ;; The replacement holds a character outside ASCII (and outside
    ;; BASE-CHAR on Lisps where that is narrower) though the string is a
    ;; base string.
    (let ((result (cuneiform:replace-all base "b" (string (code-char #x160)))))
      (expect-equal (list 97 #x160 99) (map 'list #'char-code result)
                    :description "a replacement wider than the string's element type"))))

(deftest replace-all-on-long-input
    (:suite hardening
     :claim "REPLACE-ALL handles a string of 200,000 characters with 100,000 occurrences")
  (let* ((string (make-string 200000 :initial-element #\a))
         (result (cuneiform:replace-all string "aa" "b")))
    (expect-equal 100000 (length result))
    (expect (every (lambda (ch) (char= ch #\b)) result) "every pair was replaced")))

;;; GET-SIGN-FOR-READING

(deftest readings-of-the-wrong-type-give-nil
    (:suite hardening
     :claim "GET-SIGN-FOR-READING returns NIL, and signals nothing, for an argument that is not a string, for the empty string and for a sign's name that is not a reading")
  (dolist (argument (list nil 'a :a 42 #\a '("a") #p"a" "" " a" "a " "pi" "numeral-two-ash"))
    (expect-equal nil (cuneiform:get-sign-for-reading argument)
                  :description (format nil "the argument ~S" argument))))

(deftest a-reading-of-a-missing-sign-signals
    (:suite hardening
     :claim "When a reading names a sign that is not in *CUNEIFORM-SIGNS*, GET-SIGN-FOR-READING signals an error; 1.0.0 passed NIL to CODE-CHAR")
  (let ((cuneiform:*sign-readings* (make-hash-table :test 'equalp)))
    (setf (gethash "zz" cuneiform:*sign-readings*)
          (list :ascii "zz" :latin "zz" :signs (list "no-such-sign")))
    (expect-signals error (cuneiform:get-sign-for-reading "zz")))
  (let ((cuneiform:*cuneiform-signs* (make-hash-table :test 'equalp)))
    (expect-signals error (cuneiform:get-sign-for-reading "a")
                    :description "with an empty sign table")))

(deftest a-reading-is-all-or-nothing
    (:suite hardening
     :claim "When one of a reading's signs has no character under the limit, SIGN-CHARACTER signals an error for it and no wrong character is returned in its place")
  ;; U+12000 and U+1202D write the reading a4.  With a limit between them
  ;; the first has a character and the second does not.
  (when (cuneiform-characters-p)
    (expect-equal #x12000 (char-code (cuneiform::sign-character "a4" "a" #x12001))))
  (expect-signals error (cuneiform::sign-character "a4" "an" #x12001))
  (expect-signals error (cuneiform::sign-character "a4" "an" #x1202D)
                  :description "a limit equal to the code point")
  (expect-signals error (cuneiform::sign-character "a4" "no-such-sign")
                  :description "a sign that is not in the table"))

;;; The parser

(deftest parse-string-checks-its-arguments
    (:suite hardening
     :claim "PARSE-STRING signals a TYPE-ERROR for text that is not a string, and an error for a grammar that names no rule")
  (dolist (not-a-string (list nil 42 'sumerian #\a '(#\a) #p"cuneiform.txt"))
    (expect-signals type-error (cuneiform:parse-string not-a-string 'cuneiform:sumerian)
                    :description (format nil "the text ~S" not-a-string)))
  (expect-signals error (cuneiform:parse-string "a" 'no-such-grammar)
                  :description "a symbol that names no rule")
  (expect-signals error (cuneiform:parse-string "a" :sumerian)
                  :description "the keyword :SUMERIAN names no rule"))

(deftest parse-string-accepts-every-kind-of-string
    (:suite hardening
     :claim "PARSE-STRING takes strings with fill pointers, displaced strings and base strings, and reads only their active part")
  (let* ((line (string +linefeed+))
         (text (concatenate 'string line line "a"))
         (with-fill-pointer (make-array 3 :element-type 'character :initial-contents text
                                          :fill-pointer 2))
         (displaced (make-array 3 :element-type 'character
                                  :displaced-to (concatenate 'string "ab" text "ab")
                                  :displaced-index-offset 2)))
    (expect-values '(nil nil t) (cuneiform:parse-string with-fill-pointer 'cuneiform:sumerian)
                   :description "a fill pointer after the two blank lines: the text ends there")
    (expect-values '(nil 2 t) (cuneiform:parse-string displaced 'cuneiform:akkadian)
                   :description "a displaced string")
    (expect-values '(nil 0 t) (cuneiform:parse-string (coerce "abc" 'base-string) 'cuneiform:ascii)
                   :description "a base string")))

(deftest parse-string-on-hostile-text
    (:suite hardening
     :claim "PARSE-STRING returns its usual values for 5,000 blank lines, for a line of 100,000 characters, and for text with control characters and characters outside ASCII")
  (let ((blank-lines (make-string 5000 :initial-element +linefeed+))
        (long-line (make-string 100000 :initial-element #\a))
        (odd (coerce (list (code-char 0) (code-char 7) (code-char 127) (code-char #x160)
                           (code-char #x2082) (code-char #xFFFD))
                     'string)))
    (dolist (grammar +grammars+)
      (expect-values '(nil nil t) (cuneiform:parse-string blank-lines grammar)
                     :description (format nil "~A: 5,000 blank lines" grammar))
      (expect-values '(nil 5000 t)
                     (cuneiform:parse-string (concatenate 'string blank-lines "a") grammar)
                     :description (format nil "~A: 5,000 blank lines, then text" grammar))
      (expect-values '(nil 0 t) (cuneiform:parse-string long-line grammar)
                     :description (format nil "~A: one long line" grammar))
      (expect-values '(nil 0 t) (cuneiform:parse-string odd grammar)
                     :description (format nil "~A: control and non-ASCII characters" grammar))
      (expect-values '(nil 1 t)
                     (cuneiform:parse-string (concatenate 'string (string +linefeed+) odd) grammar)
                     :description (format nil "~A: a blank line, then those characters" grammar)))))

(deftest parse-file-refuses-a-missing-file
    (:suite hardening
     :claim "PARSE-FILE signals a FILE-ERROR for a file that does not exist, and a TYPE-ERROR or FILE-ERROR for something that names no file")
  (let ((missing (merge-pathnames "cl-cuneiform-no-such-file.txt" (uiop:temporary-directory))))
    (expect (not (probe-file missing)) "the file does not exist")
    (expect-signals file-error (cuneiform:parse-file missing 'cuneiform:sumerian)))
  (expect-signals error (cuneiform:parse-file 42 'cuneiform:sumerian)
                  :description "a number names no file"))

;; EOF
