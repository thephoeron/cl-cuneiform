;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM-TEST; Base: 10 -*-
;;;; file: t/known-answers.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package #:cl-cuneiform-test)

;;; The package and the systems

(deftest exports-are-the-published-api
    (:suite known-answers
     :claim "CL-CUNEIFORM exports exactly the eleven symbols of 1.0.0, and is also named CUNEIFORM")
  (let ((external (let (names)
                    (do-external-symbols (s :cl-cuneiform) (push (symbol-name s) names))
                    (sort names #'string<))))
    (expect-equal (sort (copy-list +exports+) #'string<) external
                  :description "the external symbols")
    (expect (eq (find-package :cuneiform) (find-package :cl-cuneiform))
            "CUNEIFORM is a nickname of CL-CUNEIFORM")
    (dolist (name '("GET-SIGN-FOR-READING" "PARSE-STRING" "PARSE-FILE" "REPLACE-ALL"))
      (expect (fboundp (find-symbol name :cl-cuneiform)) (format nil "~A is a function" name)))
    (dolist (name '("*CL-CUNEIFORM-VERSION*" "*CUNEIFORM-SIGNS*" "*SIGN-READINGS*"))
      (expect (boundp (find-symbol name :cl-cuneiform)) (format nil "~A is bound" name)))))

(deftest package-does-not-use-cl-user
    (:suite known-answers
     :claim "CL-CUNEIFORM uses COMMON-LISP, SPLIT-SEQUENCE and ESRAP, and not COMMON-LISP-USER as 1.0.0 did")
  (expect-equal (sort (list "COMMON-LISP" "ESRAP" "SPLIT-SEQUENCE") #'string<)
                (sort (mapcar #'package-name (package-use-list :cl-cuneiform)) #'string<)))

(defun semver-p (string)
  "True if STRING is three non-negative integers separated by dots."
  (let ((parts (uiop:split-string string :separator ".")))
    (and (= (length parts) 3)
         (every (lambda (part)
                  (and (plusp (length part)) (every #'digit-char-p part)))
                parts))))

(deftest versions-agree
    (:suite known-answers
     :claim "The version is a SemVer string, and the package, the system definition and the test system all give the same one")
  (let ((version cuneiform:*cl-cuneiform-version*))
    (expect (stringp version) "*CL-CUNEIFORM-VERSION* is a string")
    (expect (and (stringp version) (semver-p version)) "it has the form MAJOR.MINOR.PATCH")
    (expect-equal version (symbol-value (find-symbol "*CL-CUNEIFORM-VERSION*" :cl-cuneiform-asd))
                  :description "the variable in cl-cuneiform.asd")
    (expect-equal version (asdf:component-version (asdf:find-system "cl-cuneiform"))
                  :description "the version of the system cl-cuneiform")
    (expect-equal version (asdf:component-version (asdf:find-system "cl-cuneiform-test"))
                  :description "the version of the system cl-cuneiform-test")))

(deftest exports-are-documented
    (:suite known-answers
     :claim "Every exported function and variable has a docstring")
  (dolist (name '(cuneiform:get-sign-for-reading cuneiform:parse-string
                  cuneiform:parse-file cuneiform:replace-all))
    (expect (stringp (documentation name 'function)) (format nil "~A has a docstring" name)))
  (dolist (name '(cuneiform:*cl-cuneiform-version* cuneiform:*cuneiform-signs*
                  cuneiform:*sign-readings*))
    (expect (stringp (documentation name 'variable)) (format nil "~A has a docstring" name))))

;;; The sign table

(deftest sign-table-covers-its-code-ranges
    (:suite known-answers
     :claim "*CUNEIFORM-SIGNS* has 983 signs, one for each code point of U+12000 to U+1236E, U+12400 to U+12462 and U+12470 to U+12474")
  (let ((codes (sort (mapcar #'sign-code (sign-names)) #'<))
        (expected (loop for (low high) in +code-ranges+
                        append (loop for code from low to high collect code))))
    (expect-equal 983 (hash-table-count cuneiform:*cuneiform-signs*)
                  :description "the number of signs")
    (expect-equal expected codes :description "the code points, in order, each once")
    (expect (eq 'equalp (hash-table-test cuneiform:*cuneiform-signs*))
            "the table compares names with EQUALP")))

(deftest sign-entries-are-well-formed
    (:suite known-answers
     :claim "Each sign's name is lower-case ASCII letters, digits and hyphens; its entry is a plist of :ASCII, an ASCII string, :LATIN, a string, and :CHAR, an integer")
  (let ((bad-names '()) (bad-entries '()) (bad-ascii '()))
    (loop for (name . plist) in (table-alist cuneiform:*cuneiform-signs*)
          do (unless (and (stringp name) (plusp (length name))
                          (every (lambda (ch) (or (char<= #\a ch #\z) (digit-char-p ch) (char= ch #\-)))
                                 name))
               (push name bad-names))
             (unless (and (= (length plist) 6)
                          (stringp (getf plist :ascii)) (plusp (length (getf plist :ascii)))
                          (stringp (getf plist :latin)) (plusp (length (getf plist :latin)))
                          (integerp (getf plist :char)))
               (push name bad-entries))
             (unless (and (stringp (getf plist :ascii)) (ascii-string-p (getf plist :ascii)))
               (push name bad-ascii)))
    (expect-equal '() bad-names :description "signs with a malformed name")
    (expect-equal '() bad-entries :description "signs with a malformed entry")
    (expect-equal '() bad-ascii :description "signs whose :ASCII has a character outside ASCII")))

;; Code point, the library's name for the sign, and its name in the Unicode
;; Character Database (as SBCL 2.6.11 gives it; Unicode never changes a
;; character's name).  A spread over the block: its first and last signs,
;; signs that the readings use, numerals and punctuation.
(defparameter +known-signs+
  '((#x12000 "a")       ; CUNEIFORM SIGN A
    (#x12009 "a2")      ; CUNEIFORM SIGN A2
    (#x1200A "ab")      ; CUNEIFORM SIGN AB
    (#x1202A "aleph")   ; CUNEIFORM SIGN ALEPH
    (#x1202D "an")      ; CUNEIFORM SIGN AN
    (#x12038 "ash")     ; CUNEIFORM SIGN ASH
    (#x12040 "ba")      ; CUNEIFORM SIGN BA
    (#x1208A "e")       ; CUNEIFORM SIGN E
    (#x120FB "gar")     ; CUNEIFORM SIGN GAR
    (#x12157 "ka")      ; CUNEIFORM SIGN KA
    (#x121A0 "ki")      ; CUNEIFORM SIGN KI
    (#x121B7 "la")      ; CUNEIFORM SIGN LA
    (#x12217 "lugal")   ; CUNEIFORM SIGN LUGAL
    (#x12220 "ma")      ; CUNEIFORM SIGN MA
    (#x1227F "pi")      ; CUNEIFORM SIGN PI
    (#x122E9 "sur")     ; CUNEIFORM SIGN SUR
    (#x1230B "u")       ; CUNEIFORM SIGN U
    (#x12311 "u2")      ; CUNEIFORM SIGN U2
    (#x1236E "zum")     ; CUNEIFORM SIGN ZUM
    (#x12400 "numeral-two-ash")                         ; CUNEIFORM NUMERIC SIGN TWO ASH
    (#x12415 "numeral-one-gesh2")                       ; CUNEIFORM NUMERIC SIGN ONE GESH2
    (#x12459 "numeral-two-eshe3")                       ; CUNEIFORM NUMERIC SIGN TWO ESHE3
    (#x12462 "numeral-old-assyrian-one-quarter")        ; CUNEIFORM NUMERIC SIGN OLD ASSYRIAN ONE QUARTER
    (#x12470 "punctuation-old-assyrian-word-divider")   ; CUNEIFORM PUNCTUATION SIGN OLD ASSYRIAN WORD DIVIDER
    (#x12474 "punctuation-diagonal-quadcolon")))        ; CUNEIFORM PUNCTUATION SIGN DIAGONAL QUADCOLON

(deftest known-signs-have-their-code-points
    (:suite known-answers
     :claim "Twenty-five signs across the block have the code points the Unicode Character Database gives them")
  (loop for (code name) in +known-signs+
        do (expect-equal code (sign-code name) :description (format nil "the sign ~S" name))))

;; The signs whose names abbreviate their Unicode names: the library drops
;; "VARIANT FORM" from these numerals, or shortens it to "variant".
(defparameter +abbreviated-sign-names+
  '((#x12425 "numeral-three-shar2-variant")   ; ... THREE SHAR2 VARIANT FORM
    (#x1242F "numeral-three-sharu-variant")   ; ... THREE SHARU VARIANT FORM
    (#x12437 "numeral-three-buru-variant")    ; ... THREE BURU VARIANT FORM
    (#x1243A "numeral-three-esh16")           ; ... THREE VARIANT FORM ESH16
    (#x1243B "numeral-three-esh21")           ; ... THREE VARIANT FORM ESH21
    (#x1243C "numeral-four-limmu")            ; ... FOUR VARIANT FORM LIMMU
    (#x1243D "numeral-four-limmu4")           ; ... FOUR VARIANT FORM LIMMU4
    (#x1243E "numeral-four-limmu-variant-a")  ; ... FOUR VARIANT FORM LIMMU A
    (#x1243F "numeral-four-limmu-variant-b")  ; ... FOUR VARIANT FORM LIMMU B
    (#x12440 "numeral-six-ash9")              ; ... SIX VARIANT FORM ASH9
    (#x12441 "numeral-seven-imin3")           ; ... SEVEN VARIANT FORM IMIN3
    (#x12442 "numeral-seven-imin")            ; ... SEVEN VARIANT FORM IMIN A
    (#x12443 "numeral-seven-imin-variant")    ; ... SEVEN VARIANT FORM IMIN B
    (#x12444 "numeral-eight-ussu")            ; ... EIGHT VARIANT FORM USSU
    (#x12445 "numeral-eight-ussu3")           ; ... EIGHT VARIANT FORM USSU3
    (#x12446 "numeral-nine-ilimmu")           ; ... NINE VARIANT FORM ILIMMU
    (#x12447 "numeral-nine-ilimmu3")          ; ... NINE VARIANT FORM ILIMMU3
    (#x12448 "numeral-nine-ilimmu4")          ; ... NINE VARIANT FORM ILIMMU4
    (#x12449 "numeral-nine-ilimmu-variant")   ; ... NINE VARIANT FORM ILIMMU A
    (#x12453 "numeral-four-ban2-variant")     ; ... FOUR BAN2 VARIANT FORM
    (#x12455 "numeral-five-ban2-variant")     ; ... FIVE BAN2 VARIANT FORM
    (#x1245D "numeral-one-third-variant-a")   ; ... ONE THIRD VARIANT FORM A
    (#x1245E "numeral-two-thirds-variant-a"))) ; ... TWO THIRDS VARIANT FORM A

(defun name-from-unicode (unicode-name)
  "The library's name for the sign whose Unicode name a Lisp gives as
UNICODE-NAME, such as \"CUNEIFORM_SIGN_A_TIMES_A\"."
  (let ((name (substitute #\- #\Space (substitute #\- #\_ (string-downcase unicode-name)))))
    (flet ((after (prefix replacement)
             (when (eql 0 (search prefix name))
               (concatenate 'string replacement (subseq name (length prefix))))))
      (or (after "cuneiform-sign-" "")
          (after "cuneiform-numeric-sign-" "numeral-")
          (after "cuneiform-punctuation-sign-" "punctuation-")
          name))))

(defun lisp-names-cuneiform-p ()
  "True if this Lisp has characters for cuneiform and knows their Unicode names."
  (and (cuneiform-characters-p)
       (let ((name (char-name (code-char #x12000))))
         (and name (string= "a" (name-from-unicode name))))))

(deftest sign-names-follow-unicode-names
    (:suite known-answers
     :claim "Each sign's name is the Unicode name this Lisp gives its character, without its prefix, in lower case with hyphens, except the 23 numerals listed as abbreviated; signs this Lisp has no Unicode name for are not compared")
  (unless (lisp-names-cuneiform-p)
    ;; No reference to compare with on this Lisp.  KNOWN-SIGNS-HAVE-THEIR-CODE-POINTS
    ;; still checks twenty-five names.
    (skip-trial))
  (let ((mismatches '()) (compared 0))
    (loop for (name . plist) in (table-alist cuneiform:*cuneiform-signs*)
          for code = (getf plist :char)
          for unicode-name = (char-name (code-char code))
          ;; A Lisp with an older Unicode table gives a later character a
          ;; made-up name, or none: ECL 21.2.1 calls U+12474 "U012474".
          do (when (and unicode-name (eql 0 (search "cuneiform" unicode-name :test #'char-equal)))
               (incf compared)
               (unless (string= name (or (second (assoc code +abbreviated-sign-names+))
                                         (name-from-unicode unicode-name)))
                 (push (list code name unicode-name) mismatches))))
    (observe :signs-compared compared)
    (expect (<= 879 compared) "at least the 879 signs of U+12000 to U+1236E were compared")
    (expect-equal '() mismatches :description "signs whose name differs from the Unicode name")))

(deftest sign-ascii-follows-latin
    (:suite known-answers
     :claim "The :ASCII of every sign is its :LATIN with each special character replaced as in +LATIN-TO-ASCII+, with one exception that 1.0.0 has: numeral-two-eshe3, whose :ASCII is \"1(ESHE3)\"")
  (let ((mismatches '()))
    (loop for (name . plist) in (table-alist cuneiform:*cuneiform-signs*)
          do (unless (string= (getf plist :ascii) (latin-to-ascii (getf plist :latin)))
               (push (list name (getf plist :ascii)) mismatches)))
    ;; The exception looks like a slip in the table: the sign's :LATIN starts
    ;; with 2, and "1(ESHE3)" is also the :ASCII of numeral-one-eshe3.  It is
    ;; recorded here, not corrected, because correcting it changes an output.
    (expect-equal '(("numeral-two-eshe3" "1(ESHE3)")) mismatches
                  :description "signs whose :ASCII is not their transliterated :LATIN")))

(deftest sign-transliterations-are-distinct
    (:suite known-answers
     :claim "No two signs share a :LATIN, and no two share an :ASCII except numeral-one-eshe3 and numeral-two-eshe3")
  (flet ((shared (indicator)
           (let ((seen (make-hash-table :test 'equal)) (shared '()))
             (loop for (name . plist) in (table-alist cuneiform:*cuneiform-signs*)
                   do (push name (gethash (getf plist indicator) seen)))
             (maphash (lambda (value names)
                        (when (rest names) (push (cons value (sort names #'string<)) shared)))
                      seen)
             (sort shared #'string< :key #'car))))
    (expect-equal '() (shared :latin) :description "signs sharing a :LATIN")
    (expect-equal '(("1(ESHE3)" "numeral-one-eshe3" "numeral-two-eshe3")) (shared :ascii)
                  :description "signs sharing an :ASCII")))

(deftest sign-latin-known-answers
    (:suite known-answers
     :claim "The :LATIN strings hold the special characters as single characters with the right code points, read from the UTF-8 data file whatever this Lisp's default encoding is")
  (flet ((latin-codes (name)
           (map 'list #'char-code (getf (gethash name cuneiform:*cuneiform-signs*) :latin))))
    ;; A x H-with-breve-below A
    (expect-equal '(65 #xD7 #x1E2A 65) (latin-codes "a-times-ha"))
    ;; A x GAN subscript-two @ t
    (expect-equal '(65 #xD7 71 65 78 #x2082 64 116) (latin-codes "a-times-gan2-tenu"))
    ;; 2 ( E S-with-caron E subscript-three )
    (expect-equal '(50 40 69 #x160 69 #x2083 41) (latin-codes "numeral-two-eshe3"))
    (expect-equal "AxGAN2@t" (getf (gethash "a-times-gan2-tenu" cuneiform:*cuneiform-signs*) :ascii))))

;;; The readings table

;; Every reading in 1.0.0: its name, the code points of its :LATIN, and the
;; names of its signs.  The sign values of the readings were not checked
;; against a sign list; this table records what 1.0.0 answers.
(defparameter +readings+
  '(("'a"  (#x294 97)        ("aleph"))
    ("'a2" (#x294 97 #x2082) ("hi-times-nun"))
    ("'a3" (#x294 97 #x2083) ("e2"))
    ("'a4" (#x294 97 #x2084) ("ha"))
    ("a"   (97)              ("a"))
    ("a'"  (97 #x294)        ("aleph"))
    ("a'2" (97 #x294 #x2082) ("hi-times-nun"))
    ("a'3" (97 #x294 #x2083) ("e2"))
    ("a10" (97 #x2081 #x2080) ("sha6"))
    ("a2"  (97 #x2082)       ("a2"))
    ("a3"  (97 #x2083)       ("pi"))
    ("a4"  (97 #x2084)       ("a" "an"))
    ("a5"  (97 #x2085)       ("ak"))
    ("a6"  (97 #x2086)       ("u"))
    ("a7"  (97 #x2087)       ("ha"))
    ("a8"  (97 #x2088)       ("ur"))
    ("a9"  (97 #x2089)       ("lagab-times-a"))
    ("ab"  (97 98)           ("ab"))
    ("ap"  (97 112)          ("ab"))))

;; The code points 1.0.0's GET-SIGN-FOR-READING answers, on a Lisp with
;; characters for them.
(defparameter +reading-codes+
  '(("'a" #x1202A) ("'a2" #x12134) ("'a3" #x1208D) ("'a4" #x12129)
    ("a" #x12000) ("a'" #x1202A) ("a'2" #x12134) ("a'3" #x1208D)
    ("a10" #x122B7) ("a2" #x12009) ("a3" #x1227F) ("a4" #x12000 #x1202D)
    ("a5" #x1201D) ("a6" #x1230B) ("a7" #x12129) ("a8" #x12328)
    ("a9" #x121B9) ("ab" #x1200A) ("ap" #x1200A)))

(deftest readings-table-is-as-published
    (:suite known-answers
     :claim "*SIGN-READINGS* has the nineteen readings of 1.0.0, each a plist of :ASCII, equal to its name, :LATIN and :SIGNS, with the values 1.0.0 has")
  (expect-equal 19 (hash-table-count cuneiform:*sign-readings*) :description "the number of readings")
  (expect (eq 'equalp (hash-table-test cuneiform:*sign-readings*))
          "the table compares readings with EQUALP")
  (expect-equal (mapcar #'first +readings+) (reading-names) :description "the readings")
  (loop for (reading latin-codes signs) in +readings+
        for plist = (gethash reading cuneiform:*sign-readings*)
        do (expect-equal 6 (length plist) :description (format nil "~S has three properties" reading))
           (expect-equal reading (getf plist :ascii) :description (format nil "the :ASCII of ~S" reading))
           (expect-equal latin-codes (map 'list #'char-code (getf plist :latin))
                         :description (format nil "the :LATIN of ~S" reading))
           (expect-equal signs (getf plist :signs) :description (format nil "the :SIGNS of ~S" reading))
           (expect-equal reading (latin-to-ascii (getf plist :latin))
                         :description (format nil "the :LATIN of ~S transliterates to it" reading))))

(deftest readings-name-signs-in-the-table
    (:suite known-answers
     :claim "Every sign a reading names is in *CUNEIFORM-SIGNS*, and has the code point 1.0.0 answered for that reading")
  (loop for (reading . codes) in +reading-codes+
        for signs = (getf (gethash reading cuneiform:*sign-readings*) :signs)
        do (expect-equal codes (mapcar #'sign-code signs)
                         :description (format nil "the code points of the signs of ~S" reading))))

;;; GET-SIGN-FOR-READING

(deftest readings-give-their-signs
    (:suite known-answers
     :claim "GET-SIGN-FOR-READING returns the characters 1.0.0 returned for each of the nineteen readings; on a Lisp whose characters stop short of cuneiform it signals an error and returns no wrong character")
  (loop for (reading . codes) in +reading-codes+
        do (if (cuneiform-characters-p)
               (expect-equal codes (mapcar #'char-code (cuneiform:get-sign-for-reading reading))
                             :description (format nil "the signs of ~S" reading))
               (expect-signals error (cuneiform:get-sign-for-reading reading)
                               :description (format nil "no character for the signs of ~S" reading)))))

(deftest readings-from-the-1.0.0-tests
    (:suite known-answers
     :claim "The three readings 1.0.0's Prove tests checked still give U+12000, U+12009 and U+1227F")
  (unless (cuneiform-characters-p)
    (skip-trial))
  (expect-equal (list (code-char #x12000)) (cuneiform:get-sign-for-reading "a"))
  (expect-equal (list (code-char #x12009)) (cuneiform:get-sign-for-reading "a2"))
  (expect-equal (list (code-char #x1227F)) (cuneiform:get-sign-for-reading "a3")))

;;; REPLACE-ALL

(deftest replace-all-known-answers
    (:suite known-answers
     :claim "REPLACE-ALL replaces each occurrence from the left without overlap, ignores case by default, and compares with TEST when given one")
  ;; From 1.0.0's Prove tests.
  (expect-equal "Hello, multiverse!" (cuneiform:replace-all "Hello, world!" "world" "multiverse"))
  (expect-equal "Hello, multiverse!" (cuneiform:replace-all "Hello, World!" "world" "multiverse")
                :description "the default test ignores case")
  (expect-equal "Hello, World!"
                (cuneiform:replace-all "Hello, World!" "world" "multiverse" :test #'char=)
                :description "CHAR= does not")
  (expect-equal "ba" (cuneiform:replace-all "aaa" "aa" "b") :description "matches do not overlap")
  (expect-equal "" (cuneiform:replace-all "" "a" "b") :description "the empty string")
  (expect-equal "" (cuneiform:replace-all "abab" "ab" "") :description "an empty replacement deletes")
  (expect-equal "abcabc" (cuneiform:replace-all "abc" "abc" "abcabc")
                :description "a replacement that contains the part is not searched again")
  (expect-equal "x-x-x" (cuneiform:replace-all "a-a-a" "a" "x"))
  (expect-equal "aXc" (cuneiform:replace-all "abc" '(#\b) "X")
                :description "the part may be a list of characters")
  (expect-equal "aXc" (cuneiform:replace-all "abc" (vector #\B) "X")
                :description "the part may be a vector of characters"))

;;; The parser

(deftest grammar-symbols-name-rules
    (:suite known-answers
     :claim "ASCII, LATIN, SUMERIAN and AKKADIAN each name an ESRAP rule")
  (dolist (grammar +grammars+)
    (expect (esrap:find-rule grammar) (format nil "~A names a rule" grammar))))

(deftest rules-are-named-by-own-symbols
    (:suite known-answers
     :claim "No ESRAP rule is named BLOCK or SPACE, the COMMON-LISP symbols 1.0.0 defined rules on; TEXT-BLOCK and SPACES in CL-CUNEIFORM name them now, and no symbol CL-CUNEIFORM inherits names a rule (in an image with no other grammar loaded)")
  (expect (null (esrap:find-rule 'cl:block)) "no rule named CL:BLOCK")
  (expect (null (esrap:find-rule 'cl:space)) "no rule named CL:SPACE")
  (expect (esrap:find-rule 'cuneiform::text-block) "TEXT-BLOCK names a rule")
  (expect (esrap:find-rule 'cuneiform::spaces) "SPACES names a rule")
  (let ((package (find-package :cl-cuneiform)) (inherited '()))
    (do-symbols (symbol package)
      (when (and symbol (not (eq symbol (quote character)))   ; ESRAP:FIND-RULE refuses these two
                 (not (eq (symbol-package symbol) package))
                 (esrap:find-rule symbol))
        (pushnew symbol inherited)))
    (expect-equal '() inherited :description "inherited symbols that name a rule")))

(deftest parser-known-answers
    (:suite known-answers
     :claim "PARSE-STRING returns NIL, the index after the leading blank lines (NIL when that is the end) and T, as in 1.0.0")
  ;; The four checks of 1.0.0's Prove tests, which compared only the first value.
  (expect-equal nil (cuneiform:parse-string "sumerian" 'cuneiform:sumerian))
  (expect-equal nil (cuneiform:parse-string "akkadian" 'cuneiform:akkadian))
  (expect-equal nil (cuneiform:parse-string "latin" 'cuneiform:latin))
  (expect-equal nil (cuneiform:parse-string "ascii" 'cuneiform:ascii))
  (dolist (grammar +grammars+)
    (expect-values '(nil 0 t) (cuneiform:parse-string "A-BA NAGI NU" grammar)
                   :description (format nil "~A: text with no blank line" grammar))
    (expect-values '(nil nil t) (cuneiform:parse-string "" grammar)
                   :description (format nil "~A: the empty string" grammar))
    (expect-values '(nil nil t) (cuneiform:parse-string (string +linefeed+) grammar)
                   :description (format nil "~A: one blank line" grammar))
    (expect-values '(nil 4 t)
                   (cuneiform:parse-string (format nil "  ~C~Cx" +linefeed+ +linefeed+) grammar)
                   :description (format nil "~A: two blank lines, then text" grammar))
    (expect-values '(nil 3 t)
                   (cuneiform:parse-string (format nil " ~C~Cx" +return+ +linefeed+) grammar)
                   :description (format nil "~A: a blank line ended by return and linefeed" grammar))
    (expect-values '(nil 0 t)
                   (cuneiform:parse-string (format nil "~Cx" +return+) grammar)
                   :description (format nil "~A: a return alone ends no line" grammar))
    (expect-values '(nil 0 t) (cuneiform:parse-string "   " grammar)
                   :description (format nil "~A: spaces with no line end" grammar))))

(deftest parse-file-known-answers
    (:suite known-answers
     :claim "PARSE-FILE reads its file as UTF-8 and returns what PARSE-STRING returns for the text")
  ;; The file 1.0.0's Prove tests wrote to the current directory.
  (call-with-file-of-octets
   (ascii-octets (format nil "Does this cuneiform text parse?~C~CA-BA NAGI NU~C"
                         +linefeed+ +linefeed+ +linefeed+))
   (lambda (path)
     (expect-values '(nil 0 t) (cuneiform:parse-file path 'cuneiform:sumerian))
     (expect-values '(nil 0 t) (cuneiform:parse-file (namestring path) 'cuneiform:akkadian)
                    :description "a namestring names the file as well")))
  (call-with-file-of-octets
   (ascii-octets (format nil " ~C~C~CA" +linefeed+ #\Tab +linefeed+))
   (lambda (path)
     (dolist (grammar +grammars+)
       (expect-values '(nil 4 t) (cuneiform:parse-file path grammar)
                      :description (format nil "~A: two blank lines, then text" grammar)))))
  (call-with-file-of-octets
   '()
   (lambda (path)
     (expect-values '(nil nil t) (cuneiform:parse-file path 'cuneiform:ascii)
                    :description "an empty file"))))

(deftest files-are-read-as-utf-8
    (:suite known-answers
     :claim "SLURP-FILE decodes a file as UTF-8, whatever this Lisp's default encoding is")
  ;; a, subscript two, space, S with caron: 61, E2 82 82, 20, C5 A0.
  (call-with-file-of-octets
   '(#x61 #xE2 #x82 #x82 #x20 #xC5 #xA0)
   (lambda (path)
     (expect-equal '(#x61 #x2082 #x20 #x160)
                   (map 'list #'char-code (cuneiform::slurp-file path)))))
  ;; U+12000 CUNEIFORM SIGN A is F0 92 80 80: one character where the Lisp
  ;; has one for it.
  (when (cuneiform-characters-p)
    (call-with-file-of-octets
     '(#xF0 #x92 #x80 #x80 #x0A)
     (lambda (path)
       (expect-equal '(#x12000 10) (map 'list #'char-code (cuneiform::slurp-file path)))))))

;; EOF
