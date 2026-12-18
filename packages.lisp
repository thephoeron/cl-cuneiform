;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM; Base: 10 -*-
;;;; file: packages.lisp

;;;; Copyright (c) 2014--2015, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-user)

(defpackage #:cl-cuneiform
  (:nicknames #:cuneiform)
  (:use :cl
        :split-sequence
        :esrap)
  (:export #:*cl-cuneiform-version*
           #:*cuneiform-signs*
           #:*sign-readings*
           #:get-sign-for-reading
           #:parse-string
           #:parse-file
           #:replace-all
           #:sumerian
           #:akkadian
           #:latin
           #:ascii))

(in-package :cl-cuneiform)

(defparameter *cl-cuneiform-version* #.cl-cuneiform-asd:*cl-cuneiform-version*
  "The version of CL-CUNEIFORM, a string such as \"1.0.1\".")

;; EOF
