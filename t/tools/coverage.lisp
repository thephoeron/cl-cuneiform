;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-USER; Base: 10 -*-
;;;; file: t/tools/coverage.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

;;;; Branch coverage of CL-CUNEIFORM under its cl-falsify suite, on SBCL with
;;;; sb-cover.  From the repository root:
;;;;   sbcl --non-interactive --no-userinit --load t/tools/coverage.lisp
;;;; writes an HTML report to ./coverage/ and prints the totals.

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(require :sb-cover)
(push (uiop:getcwd) asdf:*central-registry*)
;; The dependencies are loaded first, so that only the library is compiled
;; with coverage instrumentation.
(ql:quickload '("cl-falsify" "esrap" "split-sequence") :silent t)
(declaim (optimize sb-cover:store-coverage-data))
(asdf:load-system "cl-cuneiform" :force '("cl-cuneiform"))
(declaim (optimize (sb-cover:store-coverage-data 0)))
(ql:quickload "cl-cuneiform-test" :silent t)
(cl-falsify:run 'cl-cuneiform-test:all)
(sb-cover:report (merge-pathnames "coverage/" (uiop:getcwd)))
(uiop:quit 0)
