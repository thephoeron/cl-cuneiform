;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM-ASD; Base: 10 -*-
;;;; file: cl-cuneiform.asd

;;;; Copyright (c) 2014--2015, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-user)

(defpackage cl-cuneiform-asd
  (:use :cl :asdf)
  (:export #:*cl-cuneiform-version*))

(in-package :cl-cuneiform-asd)

;; DEFPARAMETER, so that loading a newer cl-cuneiform.asd into an image
;; that has seen an older one updates the version.
(defparameter *cl-cuneiform-version* "1.0.0")

(defsystem #:cl-cuneiform
  :serial t
  :description "Library for handling and parsing unicode Sumerian and Akkadian cuneiform signs, and their ASCII and Latin representations."
  :version #.*cl-cuneiform-version*
  :author "\"the Phoeron\" Colin J.E. Lupton <sysop@thephoeron.com>"
  :license "MIT"
  :homepage "https://github.com/thephoeron/cl-cuneiform"
  :bug-tracker "https://github.com/thephoeron/cl-cuneiform/issues"
  :source-control (:git "https://github.com/thephoeron/cl-cuneiform.git")
  ;; The sign tables hold characters outside ASCII.
  :encoding :utf-8
  ;; UIOP reads the sign tables and PARSE-FILE's files as UTF-8 on every
  ;; implementation.  SPLIT-SEQUENCE is not called by the library; it stays
  ;; because CL-CUNEIFORM has always loaded it.
  :depends-on (:split-sequence
               :esrap
               :uiop)
  :components ((:file "packages")
               (:file "utils")
               ;; The sign tables, read into maps.lisp when it is compiled.
               ;; Listed here so that ASDF knows the files belong to the
               ;; system.
               (:static-file "cuneiform-plist.lisp-expr")
               (:static-file "sign-readings-plist.lisp-expr")
               (:file "maps")
               (:module "grammars"
                :serial t
                :components ((:file "common")
                             (:file "ascii")
                             (:file "latin")
                             (:file "sumerian")
                             (:file "akkadian")))
               (:file "parser")
               (:file "cl-cuneiform"))
  :in-order-to ((test-op (test-op "cl-cuneiform-test"))))
;; EOF
