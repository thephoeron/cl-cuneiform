;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM-TEST; Base: 10 -*-
;;;; file: t/properties.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package #:cl-cuneiform-test)

;;; REPLACE-ALL

(deftest replace-all-agrees-with-the-oracle
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "REPLACE-ALL returns what an oracle written without SEARCH returns, with CHAR-EQUAL, with CHAR= and with the default test")
  (with-factors ((string (string-of :alphabet "abAB-" :max-length 12))
                 (part (string-of :alphabet "abAB-" :min-length 1 :max-length 3))
                 (replacement (string-of :alphabet "xyA" :max-length 3)))
    (observe :occurrences (occurrences string part #'char-equal))
    (expect-equal (replace-all-oracle string part replacement #'char-equal)
                  (cuneiform:replace-all string part replacement)
                  :description "the default test is CHAR-EQUAL")
    (expect-equal (replace-all-oracle string part replacement #'char-equal)
                  (cuneiform:replace-all string part replacement :test #'char-equal)
                  :description "with CHAR-EQUAL")
    (expect-equal (replace-all-oracle string part replacement #'char=)
                  (cuneiform:replace-all string part replacement :test #'char=)
                  :description "with CHAR=")))

(deftest replace-all-result-length
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "The result of REPLACE-ALL is as long as the string, plus the difference in length between replacement and part for each occurrence")
  (with-factors ((string (string-of :alphabet "ab" :max-length 16))
                 (part (string-of :alphabet "ab" :min-length 1 :max-length 2))
                 (replacement (string-of :alphabet "xyz" :max-length 4)))
    (let ((count (occurrences string part #'char=)))
      (observe :occurrences count)
      (expect-equal (+ (length string) (* count (- (length replacement) (length part))))
                    (length (cuneiform:replace-all string part replacement :test #'char=))))))

(deftest replace-all-without-an-occurrence
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "When the part does not occur, REPLACE-ALL returns a new string equal to its argument, and leaves the argument as it was")
  (with-factors ((string (string-of :alphabet "abc-" :max-length 12))
                 (part (string-of :alphabet "xyz" :min-length 1 :max-length 3))
                 (replacement (string-of :alphabet "abc" :max-length 3)))
    (let* ((before (copy-seq string))
           (result (cuneiform:replace-all string part replacement)))
      (expect-equal string result)
      (expect (not (eq string result)) "the result is a new string")
      (expect-equal before string :description "the argument is unchanged"))))

(deftest replace-all-with-the-part-itself
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "Replacing a part with itself under CHAR= returns an equal string, and replacing it with a part that occurs nowhere and back restores the string")
  (with-factors ((string (string-of :alphabet "aAb-" :max-length 12))
                 (part (string-of :alphabet "aAb-" :min-length 1 :max-length 3)))
    (expect-equal string (cuneiform:replace-all string part part :test #'char=))
    ;; "<" and ">" are not in the alphabet, so "<>" marks exactly the
    ;; occurrences, and replacing the marks restores them.
    (expect-equal string
                  (cuneiform:replace-all (cuneiform:replace-all string part "<>" :test #'char=)
                                         "<>" part :test #'char=))))

;;; The tables and GET-SIGN-FOR-READING

(deftest tables-ignore-case
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "A sign or reading is found under its name with any letters in upper case, and the entry found is the same object")
  (with-factors ((sign (one-of (sign-names)))
                 (reading (one-of (reading-names)))
                 (mask (integers 0 (1- (expt 2 24)))))
    (expect (eq (gethash sign cuneiform:*cuneiform-signs*)
                (gethash (flip-case sign mask) cuneiform:*cuneiform-signs*))
            "the sign's entry")
    (expect (eq (gethash reading cuneiform:*sign-readings*)
                (gethash (flip-case reading mask) cuneiform:*sign-readings*))
            "the reading's entry")))

(deftest readings-ignore-case
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "GET-SIGN-FOR-READING gives a reading's signs, one character for each name in its :SIGNS with that sign's code point, whatever the case of its letters; where this Lisp has no cuneiform characters, it signals an error")
  (with-factors ((reading (one-of (reading-names)))
                 (mask (integers 0 15)))
    (let ((flipped (flip-case reading mask))
          (codes (mapcar #'sign-code (getf (gethash reading cuneiform:*sign-readings*) :signs))))
      (observe :reading reading)
      (if (cuneiform-characters-p)
          (expect-equal codes (mapcar #'char-code (cuneiform:get-sign-for-reading flipped)))
          (expect-signals error (cuneiform:get-sign-for-reading flipped))))))

(deftest readings-return-fresh-lists
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "Each call of GET-SIGN-FOR-READING returns a new list: changing one result changes neither the next result nor the tables")
  (unless (cuneiform-characters-p)
    (skip-trial))
  (with-factors ((reading (one-of (reading-names))))
    (let* ((signs-before (copy-list (getf (gethash reading cuneiform:*sign-readings*) :signs)))
           (first (cuneiform:get-sign-for-reading reading))
           (expected (copy-list first)))
      (fill first #\x)
      (let ((second (cuneiform:get-sign-for-reading reading)))
        (expect (not (eq first second)) "two calls return different lists")
        (expect-equal expected second :description "the second result is unchanged")
        (expect-equal signs-before (getf (gethash reading cuneiform:*sign-readings*) :signs)
                      :description "the table is unchanged"))
      ;; Undo the change, so that a replay of a failing trial starts from
      ;; the same state even if the library handed out a shared list.
      (replace first expected))))

(deftest unknown-readings-give-nil
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "GET-SIGN-FOR-READING returns NIL for a string that is not a reading")
  ;; Every reading contains the letter a, which this alphabet lacks.
  (with-factors ((string (string-of :alphabet "bpqz2'- " :max-length 6)))
    (expect-equal nil (cuneiform:get-sign-for-reading string))))

(deftest sign-characters-respect-the-limit
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "SIGN-CHARACTER returns the character with the sign's code point when the code point is below the limit and this Lisp has the character, and signals an error when the limit is at or below the code point")
  (with-factors ((sign (one-of (sign-names)))
                 (shortfall (integers 0 #x12474)))
    (let ((code (sign-code sign)))
      (when (cuneiform-characters-p)
        (expect-equal code (char-code (cuneiform::sign-character "a reading" sign))
                      :description "with this Lisp's CHAR-CODE-LIMIT")
        (expect-equal code (char-code (cuneiform::sign-character "a reading" sign (1+ code)))
                      :description "with a limit just above the code point"))
      (expect-signals error (cuneiform::sign-character "a reading" sign (- code shortfall))
                      :description "with a limit at or below the code point")
      (expect-signals error (cuneiform::sign-character "a reading" sign 65536)
                      :description "with the limit of a Lisp with 16-bit characters"))))

;;; The parser

(defexperiment parse-string-consumes-leading-blank-lines
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :factors ((grammar +grammars+))
     :claim "With each of the four grammars, PARSE-STRING returns NIL, the index after the blank lines at the start of the text (NIL when that is its end) and T: 1.0.0's behaviour, unchanged")
  (with-factors ((text (string-of :alphabet +parser-alphabet+ :max-length 12)))
    (let ((expected (expected-parse text)))
      (observe :position (second expected))
      (expect-values expected (cuneiform:parse-string text grammar)))))

(deftest parse-file-agrees-with-parse-string
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "PARSE-FILE of a file returns the values PARSE-STRING returns for the text written to it")
  (with-factors ((grammar (one-of +grammars+))
                 (text (string-of :alphabet +file-alphabet+ :max-length 12)))
    (let ((expected (expected-parse text)))
      (call-with-file-of-octets
       (ascii-octets text)
       (lambda (path)
         (expect-values expected (cuneiform:parse-file path grammar)
                        :description "the oracle's values")
         (expect-values (multiple-value-list (cuneiform:parse-string text grammar))
                        (cuneiform:parse-file path grammar)
                        :description "PARSE-STRING's values"))))))

;; EOF
