;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-USER; Base: 10 -*-
;;;; file: t/package.lisp

;;;; Copyright (c) 2014--2026, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-user)

;;; The test package does not use CL-CUNEIFORM, so that every library symbol
;;; in the tests is written with its package: CUNEIFORM:NAME for the public
;;; API, CUNEIFORM::NAME for the few internal functions tested directly.

(defpackage #:cl-cuneiform-test
  (:use #:cl #:cl-falsify)
  (:export #:all))

;; EOF
