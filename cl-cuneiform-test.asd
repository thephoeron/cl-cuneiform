;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-USER; Base: 10 -*-
;;;; file: cl-cuneiform-test.asd

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

;;;; The cl-falsify test suite for CL-CUNEIFORM.  Run it with
;;;;   (asdf:test-system "cl-cuneiform")
;;;; cl-falsify (https://github.com/thephoeron/cl-falsify) is not in
;;;; Quicklisp: clone it into Quicklisp's local-projects first.

;; This file reads nothing from cl-cuneiform.asd, so it loads on its own,
;; before or after it.  The suite checks that the two versions agree.
(asdf:defsystem #:cl-cuneiform-test
  :serial t
  :version "1.0.0"
  :description "Test Suite for CL-CUNEIFORM."
  :author "\"the Phoeron\" Colin J.E. Lupton <sysop@thephoeron.com>"
  :license "MIT"
  :encoding :utf-8
  :depends-on (#:cl-cuneiform
               #:esrap
               #:uiop
               #:cl-falsify)
  :components ((:module "t"
                :serial t
                :components ((:file "package")
                             (:file "suite")
                             (:file "known-answers")
                             (:file "properties")
                             (:file "hardening"))))
  :perform (asdf:test-op (op c)
             (uiop:symbol-call :cl-falsify :test-system "CL-CUNEIFORM-TEST:ALL")))

;; EOF
