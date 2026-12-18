;;;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-CUNEIFORM; Base: 10 -*-
;;;; file: grammars/common.lisp

;;;; Copyright (c) 2014--2015, "the Phoeron" Colin J.E. Lupton <//thephoeron.com>
;;;; See LICENSE for additional information.

(in-package :cl-cuneiform)

;;; Common Parser Grammar Rules

;; ESRAP keeps one rule per symbol for the whole image, so every rule here is
;; named by a symbol of this package.  Up to 1.0.0 two were named BLOCK and
;; SPACE, which this package inherits from COMMON-LISP: any other grammar in
;; the image that named a rule CL:BLOCK or CL:SPACE replaced them, or was
;; replaced by them.  They are TEXT-BLOCK and SPACES now.

;; Whitespace

(defrule eof (! character)
  (:constant "<eof>"))

(defrule space-char (or #\Space #\Tab)
  (:text t))

(defrule newline (or #\linefeed (and #\return #\linefeed))
  (:text t))

(defrule spaces (* space-char)
  (:text t))

(defrule space-newline (and spaces (? (and newline spaces)))
  (:text t))

(defrule blank-line (and spaces newline)
  (:constant "
"))

(defrule nonindent-space (or "   " "  " " " "")
  (:text t))

(defrule line-break (and "  " normal-endline)
  (:constant '(:line-break)))

(defrule normal-endline (and spaces newline (! blank-line))
  (:text t))

(defrule endline (or line-break terminal-endline normal-endline))

(defrule terminal-endline (and spaces newline eof)
  (:text t))

(defrule whitespace (or eof space-char newline spaces space-newline blank-line nonindent-space line-break normal-endline endline terminal-endline))

(defrule text-block (not whitespace)
  (:text t))

;; EOF
