# 𒀰 CL-CUNEIFORM

[![CI](https://github.com/thephoeron/cl-cuneiform/actions/workflows/ci.yml/badge.svg)](https://github.com/thephoeron/cl-cuneiform/actions/workflows/ci.yml)
[![Quicklisp](http://quickdocs.org/badge/cl-cuneiform.svg)](http://quickdocs.org/cl-cuneiform/)
[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
[![Join the chat at https://gitter.im/thephoeron/cl-cuneiform](https://badges.gitter.im/Join%20Chat.svg)](https://gitter.im/thephoeron/cl-cuneiform?utm_source=badge&utm_medium=badge&utm_campaign=pr-badge&utm_content=badge)

Common Lisp library for handling and parsing unicode Sumerian and Akkadian cuneiform signs, and their ASCII and Latin representations.

### Running the Tests

The tests use [cl-falsify](https://github.com/thephoeron/cl-falsify), which is not in Quicklisp yet: clone it into `~/quicklisp/local-projects/` first, beside CL-CUNEIFORM. Then:

```lisp
(ql:quickload "cl-cuneiform-test")
(asdf:test-system "cl-cuneiform")
```

The known-answer tests compare the package, the sign table and the readings table with what 1.0.0 published, and the sign table with the Unicode names and code points the running Lisp knows. The property tests check `replace-all` against a second, independent implementation over drawn strings, and the table lookups and the parser over drawn input. The hardening tests give each exported function arguments of the wrong type, empty and very long input, and files that do not exist. Each test states a prediction that could be false and records its seed, so any failure can be replayed. A pass means the predictions survived the trials run: they are corroborated, not proven.

Two tools live in `t/tools/`: `coverage.lisp` (coverage with sb-cover, report in `./coverage/`) and `deliberate-breaks.lisp` (breaks the library on purpose, in a fresh SBCL for each break, to show that the tests notice).

### Supported Platforms

CI runs the test suite on GitHub Actions for every push and pull request that changes Lisp code, a sign table, a system definition or the CI itself, on Ubuntu 24.04 (x86-64), with each Lisp installed from its most recent binary release:

| Implementation | Version | Result |
|----------------|---------|--------|
| SBCL | 2.6.11 (sbcl.org binary release) | passes: 43 tests, 2281 trials |
| Clozure CL | 1.14 (binary release) | passes: 42 tests, 1 skipped |
| ECL | 21.2.1 (Ubuntu's package; ECL publishes no Linux binaries) | passes: 43 tests, 2281 trials |
| ABCL | 1.9.2 (abcl.org binary release, on OpenJDK 17.0.21.1) | passes: 40 tests, 3 skipped; no cuneiform characters (see below) |
| Clasp | 3.0.1-432-g90f0ff882 (the developers' nightly Ubuntu 24.04 package) | passes: 43 tests, 2281 trials |
| CLISP | 2.49.93+ (Ubuntu's package 1:2.49.20210628.gitde01f0f-3.1build3) | passes: 43 tests, 2281 trials |

Only SBCL's result decides whether a CI run passes; each of the others shows its own pass or fail. Results are from the CI run on 2026-12-18.

A skipped test is one that cannot be run on that Lisp. Clozure CL 1.14 gives the cuneiform characters no Unicode names, so the test that compares sign names with them has nothing to compare.

ABCL's characters are 16 bits wide, and every cuneiform character lies above that range. On ABCL the tables, `replace-all` and the parser work, but `get-sign-for-reading` signals an error, because the Lisp cannot represent the characters it would return; in 1.0.0 it returned wrong characters there. The three tests that need those characters are skipped on ABCL.

CL-CUNEIFORM *does not build* on:

- CMUCL: [esrap](https://github.com/scymtym/esrap), which the library depends on, does not compile on CMUCL 21f ([issue 6](https://github.com/thephoeron/cl-cuneiform/issues/6)), so CMUCL is not in the CI. Its characters are also 16 bits wide.

It *has not been tested* on:

- Allegro CL and LispWorks, which the CI cannot install
- GCL, which Quicklisp does not support
- or other available Common Lisp implementations

### Unicode Cuneiform Fonts

In order to make the most use of this library, you will need the unicode fonts which contain the glyphs for range 0x12000&mdash;0x123FF; you may download the required fonts from: [Unicode Fonts for Ancient Scripts](http://users.teilar.gr/~g1951d/) &mdash; recommended: Akkadian 7.15, for the full range of cuneiform characters defined in Unicode 8.0.  They are made available free for any use, without license, copyright, or trademark.  Alternatively, you may try out some of Google's web fonts which contain the cuneiform range, such as Noto Sans.

If you can see the cuneiform sign at the top of this document, fonts have been installed correctly.

### Reading Cuneiform Transcriptions

Transcription of cuneiform uses a specialized syntax:

**.** (dot): Top-level chaining of signs.

**×** (contains): The sign following the contains mark is contained within the preceding sign form.

**+** (plus): The sign following the plus mark is chained at the same level of nesting as the preceding sign form.

**&** (over): the preceding sign form is drawn stacked above the following sign form.

**%** (crossing): the following sign form is drawn over the preceding sign

**@** (opposing): the following sign form is drawn rotated 180°.  Alternate uses of **@** include terminal **@t**, signifying that the sign form is rotated 45°; and **@180**, signifying that the whole sign form is inverted, *i.e.,* rotated 180°.

**×4** (squared): the preceding sign is repeated four times, rotated, in a square formation.

As well, reading of cuneiform signs requires additional characters.  Sumerian is transcribed to the Latin alphabet using: a, e, i, u, m, n, ŋ, p, b, t, d, k, g, s, z, š, ḫ, r̂, l, r.  And Akkadian using: a, e, i, u, m, p, b, n, t, d, s, z, r, l, ṭ, ṣ, š, y, k, g, ḫ, w, q, ʔ.

**ʔ** (aleph): /ʔ/, glottal stop. In ASCII transcriptions it appears as **'**.

**Ŋ** (engma): /ŋ/, such as the English terminal phoneme in "si**ng**".  Also commonly transcribed as **G̃**.  In ASCII transcriptions, it appears as "NG" or "J".

**Ḫ** (h-breve): /ḫ/, velar fricative. In ASCII transcriptions, it appears as either "H" or "X".

**R̂** (r-circumflex): /r̂/, possibly an alveolar tap. In ASCII transcriptions, it appears as "DR".

**Š** (shin): /ʃ/, such as the English phoneme in "fi**sh**" or "**sh**ip".  In ASCII transcriptions, it appears as "SH", "SZ", or "C".

**Ṣ** (sadhe): /t͡sʼ/, possibly an alveolar ejective fricative. In ASCII transcriptions, it appears as "S,".

**Ṭ** (teth): /t'/, possibly an alveolar ejective. In ASCII transcriptions, it appears as "T,".

Subscript numerals in the transcriptions are not read, they are used for cataloging purposes.

### Roadmap

What the library does not do yet, and what each item would take, is in the [roadmap](ROADMAP.md): the signs of later Unicode versions, a full table of readings, a working parser and C-ATF output among them.

### About this release

Release 1.0.1 was prepared by Claude (Anthropic's AI model): it reviewed the code, fixed the bugs listed in the [changelog](CHANGELOG.md), and wrote the cl-falsify test suite, the CI, the [roadmap](ROADMAP.md) and the sections of this README on tests and platforms. It was orchestrated by "the Phoeron" Colin J.E. Lupton, who wrote CL-CUNEIFORM and maintains it.

### License

Copyright &copy; 2014--2015, "the Phoeron" Colin J.E. Lupton. This project has been released under the MIT License; please see `cl-cuneiform/LICENSE` for more information.
