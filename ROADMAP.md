# Roadmap

This file lists what CL-CUNEIFORM does not do yet, and what each item would
take. Nothing listed here is built in release 1.0.1. The list comes from a
read-only assessment made on 2026-12-18: the repository was read for what the
library was meant to do, and the online Assyriology resources were read for
what they hold and on what terms.

Each item has one of three states.

- **Ready to build**: the source data is at hand, its terms fit an MIT
  library, and no design decision is open.
- **Waits on decisions**: the source data is at hand, but the maintainer has
  choices to make first.
- **Later**: it needs a design, a source that is not yet usable, or judgement
  that a program cannot supply.

## What the library was meant to do

Part of the design is written down, and part of it is read from the code and
its history. The two are kept apart here, because the second part is an
inference.

Written down:

- The README's first line: a library "for handling and parsing unicode
  Sumerian and Akkadian cuneiform signs, and their ASCII and Latin
  representations".
- The README section on reading transcriptions: the operators that build
  compound signs, the Sumerian and Akkadian transliteration alphabets, and
  the ASCII spelling of each special letter.
- Issue 2: add the signs that Unicode 7.0 and 8.0 added.
- Issue 4: write Canonical ATF (C-ATF) documents, the format the Cuneiform
  Digital Library Initiative (CDLI) accepts, from several ASCII formats.
- The docstrings of the parsing functions, which name four grammars: ASCII,
  Latin, Sumerian and Akkadian.

Inferred:

- A full table of sign readings. The table has 19 entries, from "a" to
  "ap", and its file opens with an empty template for further entries. It
  looks like an alphabetical start that stopped.
- Conversion between the ASCII and Latin spellings. A converter from ASCII to
  Latin was written and commented out in 2015, then removed.
- A working parser. The four grammars are identical placeholders that match
  no text, and a tokenizer that split a line into words and signs was removed
  in 2015.

There is no design document. What a parse should return is stated nowhere.

## Sources and their terms

These are the terms as they were read on 2026-12-18, each on the source's own
pages or in its own files. They are a reader's summary, not legal advice, and
they can change.

| Source | What it holds | Terms, as read | Use here |
| --- | --- | --- | --- |
| Unicode Character Database 18.0.0 (`NamesList.txt`, `DerivedAge.txt`) | The name, code point and Unicode version of every cuneiform character | Unicode License V3: free use and redistribution, with the copyright and permission notice kept with the data or in the documentation | Usable. The notice has to be added. |
| Oracc Sign List, source file `osl.asl` (repository `oracc/osl` on GitHub, read at commit `9b5f358`) | 3,306 signs with their names, Unicode code points, sign-list numbers and readings | The file's header places it in the public domain under CC0, and the sign list's "about" page says the same of the source data. The footer of the sign list's web pages says CC BY-SA. No licence file was found at the top of the repository. | Usable on the header's word, with credit. The difference from the footer is not explained; ask the Oracc Sign List project if it matters. |
| Oracc documentation, including the C-ATF guide | The description of the ATF and C-ATF formats | Creative Commons Attribution Share-Alike 3.0 | Read it and write code that follows it. Copy none of its text into the library. |
| Oracc projects in general | Text corpora, glossaries and sign data, project by project | Share-alike by default, and a project may set other terms | Not bundled. |
| ePSD2 (the electronic Pennsylvania Sumerian Dictionary) | Sumerian dictionary and corpora | Share-alike in the page footer. The literary corpus, which comes from ETCSL, is stated as non-commercial share-alike. | Not bundled. |
| ETCSL (the Electronic Text Corpus of Sumerian Literature) | Sumerian literary texts and translations | A copyright statement and a request for citation. The page read grants no right to redistribute. | Not bundled. |
| CDLI | Catalogue and transliterations of cuneiform tablets, in C-ATF | No formal licence. Its terms say that text may be copied and reused "according to common and fair academic practice", and ask for credit. Images have their own restrictions. | A test corpus at most, never bundled, and only with the maintainer's agreement. |
| eBL (the electronic Babylonian Library) | Sign pages and text fragments | Not determined: the pages could not be read by the tools used. | None until its terms are read. |
| The Chicago Assyrian Dictionary | A dictionary of Akkadian words, as PDF volumes | Its terms of use were not read. | None. It holds words, not sign data. |

Two of these fit an MIT library: the Unicode data files and the Oracc Sign
List source file.

## Items

### 1. The signs of Unicode 7.0 and 8.0 (issue 2)

State: ready to build.

The sign table holds 983 signs: the 982 of Unicode 5.0, and U+12474 from
Unicode 7.0. Unicode 7.0 and 8.0 added 251 more.

- Unicode 7.0, 54 more: U+1236F to U+12398 (42) and U+12463 to U+1246E (12).
- Unicode 8.0, 197: U+12399 (1) and the Early Dynastic block, U+12480 to
  U+12543 (196).

Names and code points come from the Unicode data files, which settles them.
The Latin and ASCII names of the new signs are less sure. The Oracc Sign List
writes sign names in another notation than this table: it wraps compounds in
bars, groups with brackets where the table writes `+`, and puts a repeat
count before the sign where the table puts it after. A plain rewrite of its
names gives the table's own Latin name for 777 of the 948 signs compared. So
the new names would be made from the Unicode names by the rules the table
already follows, then compared with the sign list, and any name that no rule
gives would be listed for the maintainer.

This adds data and changes no existing entry, so it is a minor version: 1.1.0.
The Unicode notice has to be added with it.

### 2. Conversion between ASCII and Latin spellings

State: ready to build.

The README gives the rule for every special letter, so no outside source is
needed. One choice is open, and it is small: the README allows more than one
ASCII spelling for some letters (H or X, NG or J, SH or SZ or C), so reading
ASCII can accept them all, but writing ASCII needs one of them as the
default.

New exported functions, so a minor version.

### 3. A full table of readings

State: waits on decisions.

A cuneiform sign has many readings, and one reading can belong to several
signs. Assyriologists tell readings that sound alike apart by a number: a₂,
a₃ and so on. Which readings a sign has is a matter of scholarship, so this
table can be copied from a source but not checked by a program.

The Oracc Sign List has about 11,500 lines of readings against the 19 here.
Before any of them is taken over, these need an answer.

- **Several signs for one reading.** The table gives one sign, or one run of
  signs, for each reading. In the sign list a few hundred readings belong to
  more than one sign (446 by a rough count). Allowing that changes what the
  lookup functions return, which is a change to the API.
- **Which readings to take.** About 2,300 readings carry an `x` in place of a
  number, which means no number has been agreed. About 390 are marked
  doubtful, 168 are marked as no longer in use, and 93 are marked as
  belonging to one language.
- **The letter aleph.** The table writes it ʔ (U+0294), and the sign list
  writes it ʾ (U+02BE).
- **Variant forms.** The sign list records variant forms of a sign, with
  readings of their own.

The 19 readings here were compared with the sign list. Sixteen agree. Two are
there but marked doubtful: a₁₀ for the sign ŠA₆, and aʔ₂ for the sign
ḪI×NUN. One was not found there: ʔa₂ for the sign ḪI×NUN. None of the three
has been changed.

The counts in this section come from a rough reading of the file and may be
off by a little.

### 4. A parser for the four notations

State: later. It needs a design.

`parse-string` and `parse-file` accept the names of four grammars and return
no parse tree for any text. What each grammar should accept, and what a parse
should return, is not written down. The README's operators and the tokenizer
removed in 2015, which returned a list of words, each a list of signs, show
the direction. The Oracc documentation describes the grammar of
transliterated text in ATF.

### 5. C-ATF output (issue 4)

State: later, after item 4.

The format can be written from its published description. Two things are
open. The issue speaks of "multiple ASCII-based formats" as input and does
not name them. And checking the output against the texts CDLI holds needs
access to CDLI's data, which has no formal licence: it could serve as a test
corpus that stays outside the repository, with the maintainer's agreement.

### 6. Transliteration to cuneiform, and back

State: later, after items 3 and 4.

Turning a transliterated line into cuneiform characters needs the readings
table and the parser. Where a reading belongs to several signs, choosing one
needs the period, the place and the kind of text, which is a scholar's
judgement. The library could offer the candidates. It should not pick one
silently.

### 7. The signs of Unicode 18.0

State: later.

Unicode 18.0 added 323 cuneiform characters: U+1246F (1), U+12475 to U+1247F
(11) and U+12550 to U+12686 (311). No Unicode version between 8.0 and 18.0
added any. This goes beyond issue 2. Whether fonts and Lisp implementations
know these characters yet was not checked.

### 8. Dictionaries and text corpora

State: later, if at all.

Dictionaries of Sumerian and Akkadian words, and corpora of texts, are
outside the design as it is written down. The terms of ePSD2 and ETCSL do not
allow their data to be shipped under the MIT license, and the terms of eBL
and of the Chicago Assyrian Dictionary were not determined. A list of links
in the README would be within reach. Bundled data would not.

### 9. Review by an Assyriologist

State: later.

Whatever is taken from a source under items 1, 3 and 7 is only as good as the
source. A program can check that two sources agree, that every reading points
to a sign that exists, and that nothing was lost in the copying. It cannot
check that a reading is right. A review by someone trained in the field would
close that gap.

### 10. API documentation

State: ready to build for the API as it is. It grows with every item above.

The library exports eleven symbols: the version, the two tables,
`get-sign-for-reading`, `parse-string`, `parse-file`, `replace-all`, and the
four grammar names. The version, the tables and the functions have docstrings. The README
has no section on the API: it explains how to read transcriptions, and says
nothing of how to call the library.

API documentation would give, for each exported symbol, what it is, its
arguments, what it returns, the errors it signals and an example, and for
each table the shape of its entries. It would also say plainly what the
parser does today, which is to return no parse tree. No outside source is
needed. One choice is open: whether it lives in the README, in a file of its
own, or is generated from the docstrings.

Each later item that adds or changes an exported symbol (items 2 to 6) would
bring its own documentation with it.

## What was not verified

- Whether any reading or any sign name is correct. Sources were compared with
  each other and with the tables here, and never judged.
- The counts taken from the Oracc Sign List, which come from a rough reading
  of its source file.
- Which statement governs the Oracc Sign List source file: the CC0 notice in
  its header, or the share-alike notice in the footer of its web pages.
- The terms of eBL and of the Chicago Assyrian Dictionary.
- Whether CDLI's data can be reached and used for testing.

## About this document

This roadmap was written by Claude (Anthropic's AI model) from the assessment
described above. It was orchestrated by "the Phoeron" Colin J.E. Lupton, who
wrote CL-CUNEIFORM, maintains it, and decides what is built and when.
