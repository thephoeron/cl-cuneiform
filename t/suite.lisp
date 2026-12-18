;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM-TEST; Base: 10 -*-
;;;; file: t/suite.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package #:cl-cuneiform-test)

;;; The cl-falsify suites for CL-CUNEIFORM.  Run them with
;;; (asdf:test-system "cl-cuneiform") or (cl-falsify:run 'cl-cuneiform-test:all).
;;;
;;; Each test states a claim that a run could show to be false.  Tests over
;;; the sign tables check every entry, so they have one trial.  Tests over
;;; drawn inputs run 150 trials and ask for a failure rate below 1/50:
;;; (trials-needed 1/50) is 149 failure-free trials at the default 95%
;;; confidence.  cl-falsify prints the seed of each run and of each failing
;;; trial, and replays a failure from its seed before it gives a verdict.  A
;;; pass corroborates a claim; it never proves it.
;;;
;;; These files are ASCII only: characters outside ASCII are written as
;;; code points, so the tests read the same whatever encoding a Lisp gives
;;; its source files.

(defsuite all :documentation "Every test of CL-CUNEIFORM.")
(defsuite known-answers :parent all
  :documentation "The package, the sign tables and the functions compared with known values.")
(defsuite properties :parent all
  :documentation "Claims about the functions, tested on drawn inputs.")
(defsuite hardening :parent all
  :documentation "Wrong arguments, hostile input and misuse.")

;;; The published API of 1.0.0, which 1.0.1 keeps.

(defparameter +exports+
  '("*CL-CUNEIFORM-VERSION*" "*CUNEIFORM-SIGNS*" "*SIGN-READINGS*"
    "GET-SIGN-FOR-READING" "PARSE-STRING" "PARSE-FILE" "REPLACE-ALL"
    "SUMERIAN" "AKKADIAN" "LATIN" "ASCII"))

(defparameter +grammars+
  '(cuneiform:ascii cuneiform:latin cuneiform:sumerian cuneiform:akkadian))

;;; The Unicode code points of the signs in *CUNEIFORM-SIGNS*: 879 signs,
;;; 99 numerals and 5 punctuation marks, 983 in all.

(defparameter +code-ranges+
  '((#x12000 #x1236E) (#x12400 #x12462) (#x12470 #x12474)))

(defparameter +last-code+ #x12474)

(defun cuneiform-characters-p ()
  "True if this Lisp has characters for the cuneiform code points.  Lisps
with 16-bit characters, such as ABCL and CMUCL, don't: there
GET-SIGN-FOR-READING signals an error, and the tests expect that error."
  (< +last-code+ char-code-limit))

(defun table-alist (table)
  "The entries of the hash table TABLE as a list of (key . value), sorted by key."
  (sort (loop for key being the hash-keys of table using (hash-value value)
              collect (cons key value))
        #'string< :key #'car))

(defun sign-names ()
  (mapcar #'car (table-alist cuneiform:*cuneiform-signs*)))

(defun reading-names ()
  (mapcar #'car (table-alist cuneiform:*sign-readings*)))

(defun sign-code (name)
  (getf (gethash name cuneiform:*cuneiform-signs*) :char))

;;; Transliteration.  The :LATIN form of a sign or reading uses these
;;; characters outside ASCII; its :ASCII form replaces each as shown.

(defparameter +latin-to-ascii+
  '((#x00D7 . "x")                      ; multiplication sign
    (#x014A . "NG") (#x014B . "ng")     ; eng
    (#x0160 . "SH") (#x0161 . "sh")     ; s with caron
    (#x1E2A . "H")  (#x1E2B . "h")      ; h with breve below
    (#x0294 . "'")                      ; glottal stop
    (#x2093 . "X")                      ; subscript x
    (#x2080 . "0") (#x2081 . "1") (#x2082 . "2") (#x2083 . "3") (#x2084 . "4")
    (#x2085 . "5") (#x2086 . "6") (#x2087 . "7") (#x2088 . "8") (#x2089 . "9")))

(defun latin-to-ascii (latin)
  "The ASCII transliteration the tables give for the Latin transliteration LATIN."
  (with-output-to-string (out)
    (loop for ch across latin
          for replacement = (cdr (assoc (char-code ch) +latin-to-ascii+))
          do (if replacement
                 (write-string replacement out)
                 (write-char ch out)))))

(defun ascii-string-p (string)
  (every (lambda (ch) (< (char-code ch) 128)) string))

;;; An oracle for REPLACE-ALL, written without SEARCH: walk STRING from the
;;; left, and wherever PART matches under TEST, emit REPLACEMENT and jump
;;; past the match.

(defun replace-all-oracle (string part replacement test)
  (let ((n (length string)) (m (length part)) (i 0))
    (with-output-to-string (out)
      (loop while (< i n)
            do (if (and (<= (+ i m) n)
                        (loop for j below m
                              always (funcall test (char part j) (char string (+ i j)))))
                   (progn (write-string replacement out) (incf i m))
                   (progn (write-char (char string i) out) (incf i)))))))

(defun occurrences (string part test)
  "How many times the oracle finds PART in STRING."
  (let ((n (length string)) (m (length part)) (i 0) (count 0))
    (loop while (<= (+ i m) n)
          do (if (loop for j below m always (funcall test (char part j) (char string (+ i j))))
                 (progn (incf count) (incf i m))
                 (incf i)))
    count))

;;; An oracle for the parser.  In 1.0.0 the four grammars are placeholders:
;;; each consumes the blank lines at the start of the text and nothing else,
;;; and its result is always NIL.  A blank line is spaces and tabs ended by a
;;; linefeed or by a return and a linefeed.  1.0.1 keeps that behaviour, and
;;; these tests record it so that a change to it is seen.

(defparameter +linefeed+ (code-char 10))
(defparameter +return+ (code-char 13))

(defun blank-lines-end (text)
  "The index after the blank lines at the start of TEXT."
  (let ((n (length text)) (pos 0))
    (loop
      (let ((i pos))
        (loop while (and (< i n) (member (char text i) '(#\Space #\Tab)))
              do (incf i))
        (cond ((and (< i n) (char= (char text i) +linefeed+))
               (setf pos (1+ i)))
              ((and (< (1+ i) n)
                    (char= (char text i) +return+)
                    (char= (char text (1+ i)) +linefeed+))
               (setf pos (+ i 2)))
              (t (return pos)))))))

(defun expected-parse (text)
  "The three values PARSE-STRING returns for TEXT with any grammar: the
result NIL, the position where parsing stopped (NIL at the end of TEXT),
and T for success."
  (let ((end (blank-lines-end text)))
    (list nil (if (= end (length text)) nil end) t)))

(defun call-with-file-of-octets (octets function)
  "Call FUNCTION on the pathname of a temporary file holding OCTETS."
  (uiop:with-temporary-file (:stream out :pathname path :element-type '(unsigned-byte 8)
                             :direction :output :prefix "cl-cuneiform-test")
    (write-sequence (coerce octets '(vector (unsigned-byte 8))) out)
    :close-stream
    (funcall function path)))

(defun ascii-octets (text)
  (map 'list #'char-code text))

;;; Generators

(defparameter +parser-alphabet+
  (coerce (list #\Space #\Space #\Tab +linefeed+ +linefeed+ +linefeed+ +return+ #\a #\-)
          'string)
  "Mostly blanks and line ends, so that drawn texts often start with blank lines.")

(defparameter +file-alphabet+
  (coerce (list #\Space #\Space #\Tab +linefeed+ +linefeed+ +linefeed+ #\a #\-) 'string)
  "As +PARSER-ALPHABET+ without the return: a Lisp may translate a return
and linefeed to a linefeed when it reads a file.")

(defun flip-case (string mask)
  "STRING with the case of character I flipped where bit I of MASK is set."
  (let ((copy (copy-seq string)))
    (dotimes (i (length copy) copy)
      (when (logbitp i mask)
        (let ((ch (char copy i)))
          (setf (char copy i) (if (upper-case-p ch) (char-downcase ch) (char-upcase ch))))))))

;; EOF
