;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-USER; Base: 10 -*-
;;;; file: t/tools/deliberate-breaks.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

;;;; Shows that the tests can fail: for each break, a fresh SBCL loads the
;;;; library and its tests, breaks the library on purpose, and runs the tests
;;;; aimed at the break, each of which must end falsified.  A last fresh SBCL
;;;; runs the whole suite on the unbroken library, which must pass.  Each
;;;; break lives only in its own child process, so nothing needs restoring.
;;;; From the repository root:
;;;;   sbcl --non-interactive --no-userinit --load t/tools/deliberate-breaks.lisp

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(push (uiop:getcwd) asdf:*central-registry*)
(ql:quickload "cl-cuneiform-test" :silent t)   ; so the break forms below can be read
(in-package #:cl-cuneiform-test)

(defmacro wrapping ((name original) lambda-list &body body)
  "Replace the function NAME with one of LAMBDA-LIST and BODY, in which
ORIGINAL is the function it replaces."
  `(let ((,original (fdefinition ',name)))
     (setf (fdefinition ',name) (lambda ,lambda-list ,@body))))

(defun equal-copy (table)
  "A copy of the hash table TABLE that compares keys with EQUAL."
  (let ((copy (make-hash-table :test 'equal)))
    (maphash (lambda (key value) (setf (gethash key copy) value)) table)
    copy))

(defparameter *breaks*
  '(;; The package and the systems
    ("AKKADIAN is no longer exported"
     (unexport 'cuneiform:akkadian :cl-cuneiform)
     (exports-are-the-published-api))
    ("a twelfth symbol is exported"
     (export (intern "TRANSLITERATE" :cl-cuneiform) :cl-cuneiform)
     (exports-are-the-published-api))
    ("the CUNEIFORM nickname is gone"
     (rename-package :cl-cuneiform "CL-CUNEIFORM" '())
     (exports-are-the-published-api))
    ("the package uses COMMON-LISP-USER again (1.0.0)"
     (use-package :cl-user :cl-cuneiform)
     (package-does-not-use-cl-user))
    ("*CL-CUNEIFORM-VERSION* is not SemVer"
     (setf cuneiform:*cl-cuneiform-version* "1.0")
     (versions-agree))
    ("the system's version is left at 1.0.0"
     (setf (asdf:component-version (asdf:find-system "cl-cuneiform")) "1.0.0")
     (versions-agree))
    ("PARSE-FILE has no docstring"
     (setf (documentation 'cuneiform:parse-file 'function) nil)
     (exports-are-documented))
    ;; The sign table
    ("the sign a2 moves to U+12008"
     (setf (getf (gethash "a2" cuneiform:*cuneiform-signs*) :char) #x12008)
     (sign-table-covers-its-code-ranges known-signs-have-their-code-points
      sign-names-follow-unicode-names readings-name-signs-in-the-table
      readings-give-their-signs readings-from-the-1.0.0-tests))
    ("the sign zum is missing"
     (remhash "zum" cuneiform:*cuneiform-signs*)
     (sign-table-covers-its-code-ranges known-signs-have-their-code-points))
    ("a sign is added with a malformed name and a code point outside the ranges"
     (setf (gethash "Bad Name" cuneiform:*cuneiform-signs*)
           (list :ascii "BAD" :latin "BAD" :char #x12475))
     (sign-table-covers-its-code-ranges sign-entries-are-well-formed))
    ("the signs gan2 and gan2-tenu swap names"
     (rotatef (gethash "gan2" cuneiform:*cuneiform-signs*)
              (gethash "gan2-tenu" cuneiform:*cuneiform-signs*))
     (sign-names-follow-unicode-names))
    ("the sign table compares names with EQUAL"
     (setf cuneiform:*cuneiform-signs* (equal-copy cuneiform:*cuneiform-signs*))
     (sign-table-covers-its-code-ranges tables-ignore-case))
    ("the :ASCII of numeral-two-eshe3 becomes 2(ESHE3): an output change"
     (setf (getf (gethash "numeral-two-eshe3" cuneiform:*cuneiform-signs*) :ascii) "2(ESHE3)")
     (sign-ascii-follows-latin sign-transliterations-are-distinct))
    ("the :ASCII of a-times-ha keeps the breve-below H"
     (setf (getf (gethash "a-times-ha" cuneiform:*cuneiform-signs*) :ascii)
           (getf (gethash "a-times-ha" cuneiform:*cuneiform-signs*) :latin))
     (sign-entries-are-well-formed sign-ascii-follows-latin))
    ("the :LATIN of a-times-ha is as if its UTF-8 had been read as Latin-1"
     (setf (getf (gethash "a-times-ha" cuneiform:*cuneiform-signs*) :latin)
           (map 'string #'code-char '(65 #xC3 #x97 #xE1 #xB8 #xAA 65)))
     (sign-ascii-follows-latin sign-latin-known-answers))
    ("two signs share a :LATIN"
     (setf (getf (gethash "a-times-a" cuneiform:*cuneiform-signs*) :latin) "A")
     (sign-transliterations-are-distinct sign-ascii-follows-latin))
    ;; The readings table
    ("the reading a3 names the sign a"
     (setf (getf (gethash "a3" cuneiform:*sign-readings*) :signs) (list "a"))
     (readings-table-is-as-published readings-name-signs-in-the-table
      readings-give-their-signs readings-from-the-1.0.0-tests))
    ("a twentieth reading is added"
     (setf (gethash "zz" cuneiform:*sign-readings*) (list :ascii "zz" :latin "zz" :signs (list "a")))
     (readings-table-is-as-published))
    ("the :LATIN of the reading a2 loses its subscript"
     (setf (getf (gethash "a2" cuneiform:*sign-readings*) :latin) "a2")
     (readings-table-is-as-published))
    ("the readings table compares readings with EQUAL"
     (setf cuneiform:*sign-readings* (equal-copy cuneiform:*sign-readings*))
     (readings-table-is-as-published tables-ignore-case readings-ignore-case))
    ;; GET-SIGN-FOR-READING
    ("SIGN-CHARACTER trusts CODE-CHAR, as 1.0.0 did"
     (defun cuneiform::sign-character (reading sign &optional limit)
       (declare (ignore reading limit))
       (code-char (getf (gethash sign cuneiform:*cuneiform-signs*) :char)))
     (sign-characters-respect-the-limit a-reading-is-all-or-nothing))
    ("SIGN-CHARACTER accepts a limit equal to the code point"
     (wrapping (cuneiform::sign-character original) (reading sign &optional (limit char-code-limit))
       (funcall original reading sign (1+ limit)))
     (a-reading-is-all-or-nothing))
    ("a missing sign is passed over in silence"
     (defun cuneiform:get-sign-for-reading (sign-reading)
       (loop for sign in (getf (gethash sign-reading cuneiform:*sign-readings*) :signs)
             for code = (getf (gethash sign cuneiform:*cuneiform-signs*) :char)
             when code collect (code-char code)))
     (a-reading-of-a-missing-sign-signals))
    ("SIGN-CHARACTER answers NIL for a missing sign"
     (wrapping (cuneiform::sign-character original) (reading sign &rest more)
       (and (gethash sign cuneiform:*cuneiform-signs*)
            (apply original reading sign more)))
     (a-reading-is-all-or-nothing))
    ("GET-SIGN-FOR-READING returns its signs in reverse"
     (wrapping (cuneiform:get-sign-for-reading original) (reading)
       (reverse (funcall original reading)))
     (readings-give-their-signs))
    ("GET-SIGN-FOR-READING returns the same list on every call"
     (let ((cache (make-hash-table :test 'equalp)))
       (wrapping (cuneiform:get-sign-for-reading original) (reading)
         (or (gethash reading cache)
             (setf (gethash reading cache) (funcall original reading)))))
     (readings-return-fresh-lists))
    ("GET-SIGN-FOR-READING signals an error for what is not a reading"
     (wrapping (cuneiform:get-sign-for-reading original) (reading)
       (or (funcall original reading) (error "No such reading.")))
     (unknown-readings-give-nil readings-of-the-wrong-type-give-nil))
    ("GET-SIGN-FOR-READING answers the reading a for anything unknown"
     (wrapping (cuneiform:get-sign-for-reading original) (reading)
       (or (funcall original reading) (funcall original "a")))
     (unknown-readings-give-nil readings-of-the-wrong-type-give-nil))
    ;; REPLACE-ALL
    ("REPLACE-ALL returns a copy for an empty part"
     (wrapping (cuneiform:replace-all original) (string part replacement &rest keys)
       (if (and (typep part 'sequence) (zerop (length part)))
           (copy-seq string)
           (apply original string part replacement keys)))
     (replace-all-refuses-an-empty-part))
    ("REPLACE-ALL compares with CHAR= by default"
     (wrapping (cuneiform:replace-all original) (string part replacement &key (test #'char=))
       (funcall original string part replacement :test test))
     (replace-all-known-answers replace-all-agrees-with-the-oracle))
    ("REPLACE-ALL ignores its TEST"
     (wrapping (cuneiform:replace-all original) (string part replacement &key test)
       (declare (ignore test))
       (funcall original string part replacement))
     (replace-all-known-answers replace-all-agrees-with-the-oracle replace-all-with-the-part-itself))
    ("REPLACE-ALL replaces the first occurrence only"
     (wrapping (cuneiform:replace-all original) (string part replacement &key (test #'char-equal))
       (let ((position (search part string :test test)))
         (if position
             (concatenate 'string (subseq string 0 position) replacement
                          (subseq string (+ position (length part))))
             (funcall original string part replacement :test test))))
     (replace-all-known-answers replace-all-agrees-with-the-oracle replace-all-result-length
      replace-all-on-long-input))
    ("REPLACE-ALL drops the text after the last occurrence"
     (defun cuneiform:replace-all (string part replacement &key (test #'char-equal))
       (with-output-to-string (out)
         (loop with part-length = (length part)
               for old-pos = 0 then (+ pos part-length)
               for pos = (search part string :start2 old-pos :test test)
               while pos
               do (write-string string out :start old-pos :end pos)
                  (write-string replacement out))))
     (replace-all-known-answers replace-all-agrees-with-the-oracle replace-all-result-length
      replace-all-without-an-occurrence replace-all-with-the-part-itself))
    ("REPLACE-ALL searches its own replacements again"
     (wrapping (cuneiform:replace-all original) (string part replacement &key (test #'char-equal))
       (funcall original (funcall original string part replacement :test test)
                part replacement :test test))
     (replace-all-known-answers replace-all-agrees-with-the-oracle))
    ("REPLACE-ALL returns its argument when the part does not occur"
     (wrapping (cuneiform:replace-all original) (string part replacement &key (test #'char-equal))
       (if (search part string :test test)
           (funcall original string part replacement :test test)
           string))
     (replace-all-without-an-occurrence))
    ("REPLACE-ALL takes a symbol or a character for a string"
     (wrapping (cuneiform:replace-all original) (string part replacement &rest keys)
       (apply original (string string) part (string replacement) keys))
     (replace-all-checks-its-arguments))
    ("REPLACE-ALL takes a character for the part"
     (wrapping (cuneiform:replace-all original) (string part replacement &rest keys)
       (apply original string (if (characterp part) (string part) part) replacement keys))
     (replace-all-checks-its-arguments))
    ("REPLACE-ALL reads past a fill pointer"
     (wrapping (cuneiform:replace-all original) (string part replacement &rest keys)
       (apply original
              (if (and (stringp string) (array-has-fill-pointer-p string))
                  (let ((whole (make-string (array-total-size string))))
                    (dotimes (i (length whole) whole)
                      (setf (char whole i) (aref string i))))
                  string)
              part replacement keys))
     (replace-all-accepts-every-kind-of-string))
    ("REPLACE-ALL returns a base string"
     (wrapping (cuneiform:replace-all original) (string part replacement &rest keys)
       (coerce (apply original string part replacement keys) 'base-string))
     (replace-all-accepts-every-kind-of-string))
    ;; The parser
    ("PARSE-STRING takes a symbol for the text"
     (wrapping (cuneiform:parse-string original) (text grammar)
       (funcall original (if (symbolp text) (string text) text) grammar))
     (parse-string-checks-its-arguments))
    ("PARSE-STRING takes a keyword for the grammar"
     (wrapping (cuneiform:parse-string original) (text grammar)
       (funcall original text (if (keywordp grammar)
                                  (find-symbol (symbol-name grammar) :cl-cuneiform)
                                  grammar)))
     (parse-string-checks-its-arguments))
    ("PARSE-STRING no longer allows junk after the blank lines"
     (defun cuneiform:parse-string (text grammar) (esrap:parse grammar text))
     (parser-known-answers parse-string-consumes-leading-blank-lines parse-file-known-answers
      parse-file-agrees-with-parse-string parse-string-on-hostile-text))
    ("PARSE-STRING returns its first value only"
     (wrapping (cuneiform:parse-string original) (text grammar)
       (values (funcall original text grammar)))
     (parser-known-answers parse-string-consumes-leading-blank-lines parse-file-known-answers
      parse-file-agrees-with-parse-string parse-string-accepts-every-kind-of-string))
    ("PARSE-STRING reads past a fill pointer"
     (wrapping (cuneiform:parse-string original) (text grammar)
       (funcall original
                (if (and (stringp text) (array-has-fill-pointer-p text))
                    (let ((whole (make-string (array-total-size text))))
                      (dotimes (i (length whole) whole)
                        (setf (char whole i) (aref text i))))
                    text)
                grammar))
     (parse-string-accepts-every-kind-of-string))
    ("the Sumerian grammar starts to consume letters"
     (esrap:defrule cuneiform::sumerian-block (+ (alpha-char-p character)) (:text t))
     (parser-known-answers parse-string-consumes-leading-blank-lines))
    ("a return and linefeed no longer end a line"
     (esrap:defrule cuneiform::newline #\linefeed (:text t))
     (parser-known-answers parse-string-consumes-leading-blank-lines))
    ("a tab no longer counts as a blank"
     (esrap:defrule cuneiform::space-char #\Space (:text t))
     (parse-file-known-answers parse-string-consumes-leading-blank-lines
      parse-file-agrees-with-parse-string))
    ("the LATIN grammar is removed"
     (esrap:remove-rule 'cuneiform:latin :force t)
     (grammar-symbols-name-rules parser-known-answers))
    ("a rule is named CL:BLOCK again (1.0.0)"
     (esrap:defrule cl:block (not cuneiform::whitespace) (:text t))
     (rules-are-named-by-own-symbols))
    ("TEXT-BLOCK is renamed"
     (progn (esrap:remove-rule 'cuneiform::text-block :force t)
            (esrap:defrule cuneiform::a-block (not cuneiform::whitespace) (:text t)))
     (rules-are-named-by-own-symbols))
    ;; Files
    ("files are read as Latin-1"
     (defun cuneiform::slurp-file (path)
       (uiop:read-file-string path :external-format :latin-1))
     (files-are-read-as-utf-8))
    ("PARSE-FILE parses the name of its file"
     (defun cuneiform:parse-file (pathname grammar)
       (cuneiform:parse-string (namestring pathname) grammar))
     (parse-file-known-answers parse-file-agrees-with-parse-string parse-file-refuses-a-missing-file))
    ("PARSE-FILE ignores its grammar"
     (wrapping (cuneiform:parse-file original) (pathname grammar)
       (declare (ignore grammar))
       (funcall original pathname 'no-such-grammar))
     (parse-file-known-answers parse-file-agrees-with-parse-string))
    ("PARSE-FILE answers the empty text for a missing file"
     (wrapping (cuneiform:parse-file original) (pathname grammar)
       (if (and (typep pathname '(or string pathname)) (not (probe-file pathname)))
           (cuneiform:parse-string "" grammar)
           (funcall original pathname grammar)))
     (parse-file-refuses-a-missing-file))))

(defun child-setup ()
  "Evals that load the library and its tests in a child SBCL.  Each is read
only after the ones before it have run, so later ones can name their packages."
  (list "(load (merge-pathnames \"quicklisp/setup.lisp\" (user-homedir-pathname)))"
        (format nil "(push ~S asdf:*central-registry*)" (namestring (uiop:getcwd)))
        "(ql:quickload \"cl-cuneiform-test\" :silent t)"
        "(in-package #:cl-cuneiform-test)"
        (let ((*package* (find-package :cl-user)))
          (format nil "~S" '(defmacro wrapping ((name original) lambda-list &body body)
                             `(let ((,original (fdefinition ',name)))
                                (setf (fdefinition ',name) (lambda ,lambda-list ,@body))))))
        (let ((*package* (find-package :cl-user)))
          (format nil "~S" '(defun equal-copy (table)
                             (let ((copy (make-hash-table :test 'equal)))
                               (maphash (lambda (key value) (setf (gethash key copy) value)) table)
                               copy))))))

(defun child-script (break-form tests)
  "Evals for a child SBCL: load, break, run TESTS, print each verdict."
  (let ((*package* (find-package :cl-user)))
    (append (child-setup)
            (list (format nil "(handler-bind ((warning (function muffle-warning))) ~S)" break-form)
                  (format nil "(dolist (name (quote ~S))
  (format t \"~~&VERDICT ~~A ~~A~~%\" name
          (cl-falsify:result-verdict (first (cl-falsify:report-results (cl-falsify:run name :print nil))))))" tests)
                  "(uiop:quit 0)"))))

(defun run-child (evals)
  (uiop:run-program (list* "sbcl" "--noinform" "--non-interactive" "--no-userinit"
                           (loop for e in evals append (list "--eval" e)))
                    :output :string :error-output :output :ignore-error-status t))

(defun verdicts (output)
  (with-input-from-string (in output)
    (loop for line = (read-line in nil) while line
          when (and (> (length line) 8) (string= "VERDICT " line :end2 8))
            collect (subseq line 8))))

(let ((failures 0) (n 0) (checks 0)
      (untargeted (set-difference (mapcar #'test-name (list-tests 'all))
                                  (loop for b in *breaks* append (third b)))))
  (when untargeted
    (format t "~&No break is aimed at: ~{~A~^, ~}~%" untargeted)
    (incf failures))
  (dolist (b *breaks*)
    (destructuring-bind (description form tests) b
      (incf n)
      (incf checks (length tests))
      (let* ((vs (verdicts (run-child (child-script form tests))))
             (caught (and vs (every (lambda (v) (search "FALSIFIED" v)) vs) (= (length vs) (length tests)))))
        (unless caught (incf failures))
        (format t "~&~:[NOT CAUGHT~;caught    ~]  ~A~%~{            ~A~%~}" caught description vs))))
  (let* ((output (run-child (append (child-setup)
                                    (list "(format t \"~&VERDICT all ~A~%\" (cl-falsify:report-passed-p (cl-falsify:run (quote cl-cuneiform-test:all) :print nil)))"
                                          "(uiop:quit 0)"))))
         (clean (equal (verdicts output) '("all T"))))
    (format t "~&~D of ~D breaks caught (~D test verdicts); unbroken suite ~:[FAILED~;passes~]~%"
            (- n failures) n checks clean)
    (uiop:quit (if (and clean (zerop failures)) 0 1))))
