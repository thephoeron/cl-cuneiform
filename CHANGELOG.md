# Changelog

All notable changes to CL-CUNEIFORM are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.1] - 2026-12-18

A maintenance release: bug fixes and hardening. The eleven exported symbols
and their lambda lists are unchanged. Every value 1.0.0 returned for input it
handled correctly is unchanged too, except one entry of the sign table that
was wrong and is corrected. Two calls that went wrong silently in 1.0.0 now
signal an error. These three are listed first under Fixed.

### Fixed

- The sign `numeral-two-eshe3` (U+12459, CUNEIFORM NUMERIC SIGN TWO ESHE3)
  had the ASCII transliteration `1(ESHE3)`, the same as `numeral-one-eshe3`.
  It is now `2(ESHE3)`, in line with its Latin transliteration `2(EŠE₃)`.
  Code that looked for the old value under this sign will no longer find
  it.
- `replace-all` with an empty `part` never returned: it wrote the
  replacement without end. It now signals an error.
- `get-sign-for-reading` returned wrong characters, without any error, on a
  Lisp whose characters are 16 bits wide (ABCL 1.9.2 gave U+2000 for the
  sign at U+12000). It now signals an error there, saying that the Lisp has
  no character for the sign. On Lisps with full Unicode characters its
  results are the same as in 1.0.0.
- The sign tables and the files `parse-file` reads were opened with the
  Lisp's default external format. They are now read as UTF-8 everywhere,
  through UIOP, so a Lisp whose default is another encoding (LispWorks on
  Windows, for one) reads the same characters.
- The grammar rules for blank space and for a block of text were defined on
  the symbols `cl:space` and `cl:block`. Esrap rules are global to their
  symbol, so they collided with any other grammar in the same image that
  used those names. They are now defined on `cl-cuneiform::spaces` and
  `cl-cuneiform::text-block`. Both are internal names.
- `(asdf:test-system "cl-cuneiform")` ran nothing, because the system had no
  test operation. It now runs the test suite.
- `cl-cuneiform-test.asd` could not be loaded before `cl-cuneiform.asd`: it
  read a variable of the other file's package when it was read.
- A change to a sign table did not make ASDF recompile the code the table is
  compiled into. The two tables are now components of the system, so it
  does.
- Loading a newer `cl-cuneiform.asd` into an image that had loaded an older
  one kept the old value of `*cl-cuneiform-version*`.
- The package `cl-cuneiform` used `cl-user`, so any symbol a Lisp or a user
  had exported from `cl-user` could conflict with the library's own.

### Changed

- `replace-all` and `parse-string` check the types of their arguments and
  signal a `type-error` for a wrong one. `replace-all` builds its result as
  a string of `character`, whatever the Lisp's default string element type.
- `get-sign-for-reading` signals an error if a reading names a sign that is
  not in `*cuneiform-signs*`. No reading in the table does; the tests check
  it.
- The system depends on UIOP by name. UIOP comes with ASDF 3, so there is
  nothing new to install.
- The system definition names its home page, bug tracker and source
  repository, and its encoding, UTF-8.
- Every exported symbol has a documentation string.

### Added

- A test suite written with [cl-falsify](https://github.com/thephoeron/cl-falsify)
  in place of the Prove suite: 43 tests of the exported API, the two tables
  and the parser's present behaviour, with seeded trials.
- `t/tools/coverage.lisp`, which measures coverage with sb-cover, and
  `t/tools/deliberate-breaks.lisp`, which breaks the library on purpose to
  show that the tests notice.
- Continuous integration on GitHub Actions for SBCL, Clozure CL, ECL, ABCL,
  Clasp and CLISP.
- This changelog.
- `ROADMAP.md`, which lists what the library does not do yet (the signs of
  later Unicode versions, a full table of readings, a working parser, C-ATF
  output, API documentation), the sources each item could draw on and their terms of use. It
  adds no code.

### Removed

- The Travis CI configuration, and the Prove test suite with its dependency
  on Prove.

### Known and left as they are

- The parser is still the placeholder it was in 1.0.0: for every grammar,
  `parse-string` and `parse-file` consume leading blank lines and return no
  parse tree. The tests record this behaviour so that a change to it is
  noticed; they do not endorse it.
- `split-sequence` is still a dependency, though the library does not call
  it.

[1.0.1]: https://github.com/thephoeron/cl-cuneiform/compare/bcec8b2...v1.0.1
