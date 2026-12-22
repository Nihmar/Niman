# Look up: a word's meaning, from dictionaries downloaded per language (#1379)

Selecting a word in a book, a PDF, a scan's recognized line, a note's read
view or the editor, and reading what it means. Written before the code
(2026-11-27), as the plan the work follows; the screens are in
[docs/design/dictionary](../design/dictionary/README.md).

The constraint that shapes it is the one OCR set: **every platform gets the
same feature, and the app does not grow.** Windows and Linux have no
system dictionary at all, and Android has none an app can read, so the only
way to give all five the same capability is a dictionary of our own, on
the device. It is downloaded per language from inside the app, the first
time it is needed, as the OCR's languages are.

## Where things stood

- **Books, a note's read view and the OCR's Text pane select the same
  way**: `ReadSelectionArea` (`markdown/render/read_selection.dart`),
  Flutter's `SelectionArea` over the blocks. A selection is a
  `ReadSelection` — the block's first line, the start and end in its
  text, the text selected — and its menu offers `ReadSelectionAction`s:
  in a book *Read aloud from here*, *Highlight*, *Annotate* and *Link to
  this place* (`epub_pane_state.dart`), then Flutter's Copy and Select
  all. An action added there reaches all three surfaces.
- A long-press on a phone and a double-click on the desktop already select
  a word; nothing knows "the word under the finger" otherwise.
- **The book's language is known**: `EpubDocument.language`
  (`dc:language`, BCP 47), which picks the read-aloud voice (#1276).
- **PDFs select through pdfrx**: `_selectionMenu` in
  `pdf_document_view_state.dart` adds Highlight and Annotate to pdfrx's
  list, which `pdf_selection_menu.dart` draws compact for a pointer;
  `getSelectedText()` gives the text. **A PDF has no language for us**:
  `pdfrx_engine` 0.9.3 exposes neither the document's metadata nor its
  catalog's `/Lang`.
- **A scan's recognized line is picked whole** (`_lineMenu`, #596): an
  `OcrLine` keeps its text and the line's box, and the `.ocr.md` sidecar
  keeps lines, not words.
- **The editor's context menu** (`editor/editor_context_menu.dart`) has a
  group for the word at the caret, the spelling's suggestions and *Add to
  dictionary*.
- **Flutter already hands a selection to other apps on Android**:
  `SelectableRegion` adds the `ACTION_PROCESS_TEXT` handlers, and the
  manifest has the `<queries>` entry for them, so an installed dictionary
  app already shows in a book's and a note's selection menu (not in the
  PDF's, which pdfrx builds, nor in the editor's). That stays as it is.
  (Since 2026-12-22 Niman lists them itself, a book's and a PDF's behind
  *More* in [the selection's bar](epub-reader.md#a-selections-bar-under-a-thumb).)
- **Downloads have a shape**: `core/download/` (`Downloadable`, the
  downloader) fetches the transcription models and the OCR's engine and
  languages into the support folder, each pinned by size and SHA-256 in a
  generated catalog; the OCR engine is published on a prerelease
  (`ocr-engine-N`).
- **"Dictionary" already means something**: the spelling's personal
  dictionary (`spellcheck/personal_dictionary.dart`, *Add to dictionary*,
  #60).

## What was weighed

| Source | Where | Why not now |
|---|---|---|
| Dictionary Services (`DCSCopyTextDefinition`) and the Look Up panel (`NSView.showDefinition`) | macOS | One platform; no choice of dictionary or language without private API |
| `UIReferenceLibraryViewController` (Flutter's `LookUp.invoke`) | iOS | One platform; a system sheet whose text the app cannot read, so it cannot be annotated |
| `ACTION_PROCESS_TEXT`, the ColorDict intent | Android | Hands the word to whatever app is installed; already offered by Flutter where its selection is used |
| None | Windows | — |
| `dictd` (RFC 2229) | Linux | Rarely installed; `dict.org` is plain TCP |
| Online (Wiktionary REST, `en.wiktionary` only) | all | Sends the word out; the endpoint is in RESTBase's deprecation |
| StarDict / dictd files the user brings | all | Wanted later, not in the first round (decision 3) |

They are not rejected: they are what a later round can add on top of the
packs, each a decision of its own (see *Not now*).

The data the packs are built from is
[wiktextract](https://github.com/tatuylonen/wiktextract)'s extraction of
Wiktionary, published by kaikki.org: definitions, parts of speech,
examples, and the inflected forms with the lemma each belongs to
(`forms`, `form_of`) — the meaning and the lemmatisation from one source.
Its per-language downloads are deprecated; the raw dumps are not
(checked 2026-11-27: the English edition 2.9 GB gzipped, extracted
2026-10-30 from the 2026-10-01 dump, refreshed weekly). Hunspell's `it_IT`
carries no morphology (`st:`/`po:`), and Snowball gives stems, not lemmas,
so neither finds *caminetto* from *caminetti*.

## Decisions (2026-11-27)

1. **One engine, the same on all five platforms**: dictionaries on the
   device, read by Niman. No system dictionary, no network, no other app is
   consulted by the look-up.
2. **Packs downloaded per language** from inside the app — the only source
   in the first round. One pack per language.
3. **Not in the first round**: importing StarDict or dictd files, the
   systems' dictionaries, online look-up. The engine reads StarDict anyway
   (decision 15), so an import, if it comes, does not change it.
4. **The catalog is the app's languages**, the 37 of
   `AppLanguages.supported` (`core/language.dart`), as 35 packs: Croatian,
   Serbian and Bosnian share one Serbo-Croatian pack, as Wiktionary does
   (see *The packs*).
5. **Definitions in the language itself** wherever wiktextract extracts
   that language's own Wiktionary, its inflected forms completed from the
   English edition's where its own lack them; every other language is
   glossed in English, from the English edition. Each catalog row says
   which.
6. **The command is *Significato*** (English *Look up*); **the settings area
   is *Dictionaries***. The personal dictionary stays under Spelling. In
   the vocabulary: *dictionary* is a pack of meanings, *personal
   dictionary* is the spelling's words.
7. ***Significato* is offered for every selection**, not only a single
   word, so a menu never changes shape under the thumb. In a book on a
   phone it comes **first**, where the bar keeps it in sight, and *Read
   aloud from here* moves to second (the book's row keeps its speaker).
   Elsewhere it comes after the surface's own first actions; with a
   pointer it has a shortcut (proposed Ctrl+D / Cmd+D).
8. **The panel**: a sheet at half height on a phone, a panel of about
   380 px under the selection on the desktop, never over the line read;
   Esc or a click outside closes it, and selecting another word while it
   is open updates it. It shows the headword (the lemma), the form read
   that led to it, the language, the senses by part of speech with their
   examples, the forms and the nearby entries (each looks itself up), and
   the pack and its licence.
9. **No definition** shows the nearby entries (*Did you mean*); **no pack
   for the language** offers that pack with its size, downloads it in the
   panel and looks the word up when it ends.
10. **The language**: a book's is `dc:language`; a PDF's is the library's
    first spelling language (`spellDictionaries`) until the panel's chip
    changes it, and the choice is kept for that file; a note's is the
    library's first spelling language. The chip is always there, since a
    book in one language quotes another. No guessing from the text.
11. **The whole selection is looked up first**, since dictionaries have
    entries like *a priori*; failing that, its first word.
12. **The panel's actions are *Copy* and *Annotate with the definition***:
    the annotation sheet opens for the passage with the definition as its
    text. Flashcards come later (*Not now*).
13. **A scan's line in the first round**: *Significato* comes first in the
    line's menu, and the panel opens with the line's words as chips over
    the meaning, the one under the tap chosen, estimated from where the
    tap fell along the line's box. The sidecar's format does not change;
    per-word boxes (`RIL_WORD`) stay a possible refinement.
14. **The packs live in the support folder**, `<support>/dictionary/<id>/`,
    not in a library: they are not notes, a library syncs, and an English
    pack weighs a hundred megabytes. Which packs are installed is read
    from the folder; there is no order to keep, one pack being one
    language.
15. **A pack is a StarDict 3.0.0 dictionary** — `.ifo`, `.idx`,
    `.dict.dz` (dictzip), `.syn` — whose `.syn` carries the inflected
    forms. Its entries are a fixed HTML subset the pipeline writes
    (headword, part of speech, numbered senses, examples, forms), which
    the panel draws with its own widgets; arbitrary HTML waits for an
    import.
16. **The index is a rebuildable sidecar** beside the pack's files, built
    once on an isolate when the pack is installed: deleting it rebuilds
    it. Its shape is the engine's first measurement (see *The engine*).
17. **Published on a prerelease, pinned in the app**, as the OCR engine
    is: a tag `dictionary-pack-N` makes a workflow build every pack and
    publish it; a generated catalog in `lib/src/dictionary/` pins each
    pack's URL, size and SHA-256 for `Downloadable`.
18. **The packs are CC BY-SA 4.0 and GFDL**, Wiktionary's licences, as
    files apart from the MIT code; the attribution is in each `.ifo`, on
    the panel's foot and in the settings, citing wiktextract. No GPL code
    or data is added.

## The packs

The 37 languages and where their definitions come from. *Own edition*
means wiktextract extracts that language's Wiktionary, a "work in
progress" by kaikki's own words: the pipeline measures each, and a
language whose edition does not hold up ships the English-glossed pack
instead — the bar is set in phase 2, from the numbers, and the record is
updated with it. The senses are the English edition's count for the
language (kaikki.org, 2026-10-30), a measure of what an English-glossed
pack would hold.

| Language | App id | Definitions | English edition's senses |
|---|---|---|---|
| English | `en` | own edition | 1,795,048 |
| French | `fr` | own edition (Wiktionnaire, 702 MB gz) | 460,826 |
| German | `de` | own edition (296 MB gz) | 634,188 |
| Spanish | `es` | own edition (98 MB gz) | 879,175 |
| Portuguese | `pt` | own edition (36 MB gz) | 527,775 |
| Chinese | `zh` | own edition (224 MB gz) | 392,965 (+ Mandarin 113,730) |
| Japanese | `ja` | own edition (62 MB gz) | 237,987 |
| Italian | `it` | own edition (42 MB gz) | 720,157 |
| Dutch | `nl` | own edition (129 MB gz) | 190,953 |
| Polish | `pl` | own edition (132 MB gz) | 267,966 |
| Czech | `cs` | own edition (38 MB gz) | 85,607 |
| Greek | `el` | own edition (110 MB gz) | 112,999 |
| Turkish | `tr` | own edition (44 MB gz) | 60,762 |
| Hindi | `hi` | English | 58,698 |
| Swedish | `sv` | English | 347,823 |
| Norwegian | `nb` | English (Bokmål) | 94,218 |
| Danish | `da` | English | 68,361 |
| Basque | `eu` | English | 20,766 |
| Catalan | `ca` | English | 228,485 |
| Galician | `gl` | English | 248,965 |
| Finnish | `fi` | English | 312,312 |
| Romanian | `ro` | English | 148,191 |
| Hungarian | `hu` | English | 90,796 |
| Croatian, Serbian, Bosnian | `hr`, `sr`, `bs` | English (Serbo-Croatian, one pack) | 92,304 |
| Slovak | `sk` | English | 21,613 |
| Slovenian | `sl` | English | 9,553 |
| Estonian | `et` | English | 17,082 |
| Latvian | `lv` | English | 172,708 |
| Lithuanian | `lt` | English | 35,040 |
| Bulgarian | `bg` | English | 76,441 |
| Ukrainian | `uk` | English | 82,051 |
| Belarusian | `be` | English | 17,112 |
| Macedonian | `mk` | English | 76,803 |
| Albanian | `sq` | English | 33,499 |
| Icelandic | `is` | English | 32,882 |

- **One pass over the English edition** (24.8 GB of JSONL, streamed from
  the gzip, never held) splits every language at once: it gives the 22
  English-glossed packs and the forms the 13 own-edition packs borrow.
  Each own edition is a download of its own.
- **Sizes are measured by the pipeline**, not guessed; the settings show
  them before a download. The English pack is the largest by far; if it is
  too large for a phone, the pipeline can leave out what a reader needs
  least (etymologies are never kept; translations into other languages,
  pronunciation and archaic-only senses are candidates), and the record
  says what was cut.
- **A Serbo-Croatian entry is written in both scripts** on Wiktionary, so
  a Serbian book in Cyrillic and a Croatian one in Latin find it; the
  pipeline keeps both spellings as keys.
- **Nynorsk is not one of the app's languages**: a book tagged `nn` finds
  no pack and is offered to change the language.

### The first real build (2026-11-30)

The third run of `dictionary-pack-1` built all 35 packs in 36 minutes on a
hosted runner, 1.83 GB in all. The first run had failed on the inflection
tables (see the `forms` division below); the second added the logs that
showed why.

**Download sizes,** as uncompressed `.tar` archives:

| Pack | Archive | Of which `.syn` |
|---|---|---|
| fi | 619 MB | 597 MB (27,278,452 forms) |
| fr | 271 MB | 134 MB |
| de | 173 MB | 95 MB |
| el | 91 MB | 43 MB |
| en | 91 MB | 5 MB |
| tr | 85 MB | 69 MB |
| es | 62 MB | 28 MB |
| it | 34 MB | 12 MB |

Every other pack is under 35 MB, and 15 of them are under 10 MB.

**Own-edition coverage** is the share of the English edition's headwords
for the language that the own edition also has:

| Edition | Coverage | Edition | Coverage |
|---|---|---|---|
| fr | 94.3% | es | 60.4% |
| nl | 77.0% | pt | 50.7% |
| de | 76.7% | zh | 46.3% |
| el | 73.2% | ja | 38.4% |
| tr | 65.2% | cs | 37.6% |
| it | 63.1% | pl | 31.0% |

**Decided by the owner on these numbers:**
1. **The archive is gzipped** (`niman-<code>.tar.gz`). The lists of words
   in `.syn` and `.idx` compress well.
2. **Possessive and clitic forms are left out** of `.syn` and of the
   entries. In agglutinative languages they multiply the forms without
   being dictionary words: Finnish *talossani*, "in my house", and
   *talossakin*. The cases, numbers, persons, tenses and participles stay,
   so *talossa* still finds *talo*.
3. **Own editions are merged with an English fallback; there is no bar.**
   - A word the language's own edition defines is defined there.
   - A lemma only the English edition has is included with its English
     definition, marked as such in the panel.
   - The English edition's inflection pages only feed `.syn`.
   - This replaces the bar of *The packs*: every own-edition language now
     finds every word either edition knows.

### The build that shipped (2026-11-30)

The prerelease of the first build was deleted, and `dictionary-pack-1` was
published again from 04bb923ae. The packs are gzipped, possessive and
clitic forms are left out, and the own editions are merged with the
English fallback. The run took 38 minutes, and the catalog it generated is
committed.

**The total fell from 1.83 GB to 0.67 GB.**

| Pack | `.tar.gz` | Of note |
|---|---|---|
| fr | 135 MB | 11,750 fallback entries |
| de | 87 MB | 27,875 fallback entries |
| en | 72 MB | |
| el | 40 MB | |
| nl | 39 MB | |
| fi | 37 MB | was 619 MB; 25,093,274 possessive forms left out |
| es | 34 MB | |
| pl | 27 MB | |
| it | 23 MB | 540,964 own entries, 101,255 fallback |
| tr | 22 MB | 679,344 possessive forms left out |
| ja | 17 MB | 40,796 fallback entries |
| zh | 17 MB | 132,017 fallback entries |
| pt | 16 MB | |

Every other pack is 12 MB or less, and sl, the smallest, is 0.7 MB.

**What the merge and the filters did:**
- Every merged pack now covers 100% of the English edition's lemmas for
  its language.
- In the languages that are not agglutinative, the possessive and clitic
  filters took out next to nothing. Two exceptions:
  - Czech lost 16,301 forms, which are the possessive adjectives' (*matčin*);
  - Hungarian lost 229,173.

## The pack format, version 1

This is the contract between the pipeline, which writes a pack, and the
engine, which reads one. Both are tested against it, and a change to it
bumps `niman-pack`.

**Files.** A pack is the folder `<support>/dictionary/<id>/` holding
`<id>.ifo`, `<id>.idx`, `<id>.dict.dz` and `<id>.syn`.
- `<id>` is `niman-<code>`, where `<code>` is the app's language id
  (`niman-it`). The Serbo-Croatian pack is `niman-sh`.
- The engine also reads an uncompressed `<id>.dict`, which is what a
  fixture, or a build without the `dictzip` tool, writes.
- The engine's sidecar is `<id>.niman-index`, written next to the other
  files by the engine. It is never published.

**`.ifo`.** The StarDict 3.0.0 keys: `version=3.0.0`, `bookname`,
`wordcount`, `synwordcount`, `idxfilesize`, `idxoffsetbits=32`,
`sametypesequence=h`, `author`, `website`, `description`, `date`.
Niman adds keys of its own, which StarDict ignores:
- `niman-pack=1`
- `languages=it` (several, comma-separated, for `niman-sh`: `hr,sr,bs`)
- `definitions=it`: the language the glosses are written in
- `fallback=en`: only in a pack merged with the English edition (the own
  editions but `en`), where a headword its own edition lacks is defined
  from the English edition (see *An entry*)
- `source=it.wiktionary+en.wiktionary`
- `license=CC BY-SA 4.0; GFDL`

`description` carries the attribution and the wiktextract citation.

**`.idx`.** One entry per headword, keeping its case. *Polish* and
*polish* are two entries. Each entry holds every part of speech of that
headword. The entries are sorted as StarDict sorts them
(`g_ascii_strcasecmp`, then `strcmp`), which keeps the pack readable by
other StarDict tools.

**Lookup order.** The engine never binary-searches the `.idx` itself. It
builds its sidecar from every `.idx` and `.syn` key, under its own
normalization (decision 16), so the two sides need not agree on any
order but StarDict's.

**`.syn`.** One record per key that is not a headword:
- an inflected form (`caminetti`);
- an alternative spelling;
- the other script of a Serbo-Croatian entry.

Each record points at the `.idx` entry of its lemma. A form shared by two
lemmas has one record per lemma.

A form that is also a headword keeps its record. *Ancora* is an adverb and
a noun, and also a form of *ancorare*, whose entry the headword does not
always name. The record is left out only when the form's own entry
already names that lemma in a `form-of` paragraph (below). A look-up then
returns the headword's entry and the lemma's, headword first.

**An entry** is UTF-8 HTML. The grammar is closed. Text is escaped (`&amp;`
`&lt;` `&gt;` `&quot;`), and nothing outside it is written.

**Fallback entries.**
- The root `<div class="entry">` may carry `data-definitions="en"`. Its
  glosses are then in that language, not in the pack's `definitions`:
  this is a fallback entry, and the panel says *Definition in English*.
- An entry with no attribute is in the pack's `definitions` language.
- Only a lemma falls back. An English entry whose every sense is a form
  of another becomes no entry; its form leads to the lemma through
  `.syn`.

```html
<div class="entry">
  <h1>caminetto</h1>
  <section data-pos="noun" data-tags="masculine">
    <ol>
      <li><span class="q">figurative</span> Gloss text, with <i>italic</i>
        and <b>bold</b> only.
        <ul class="ex"><li>accendere il caminetto</li></ul></li>
    </ol>
    <p class="form-of" data-tags="plural">camino</p>
  </section>
  <div class="forms"><span data-tags="plural">caminetti</span></div>
</div>
```

- `data-pos` is wiktextract's part-of-speech code (`noun`, `verb`,
  `adj`…). `data-tags` is a space-separated list of wiktextract tags
  (`masculine`, `plural`…).
  - The panel draws both in the app's language, from its strings. A pack
    holds no UI words.
- `<span class="q">` is a sense's qualifier (wiktextract's `raw_tags` or
  `topics`), as the source wrote it, in the pack's language. A sense has
  none or one.
- `<p class="form-of">` appears when the section is itself an inflected
  form ("plural of *camino*"). Its text is the lemma, which the panel
  makes a look-up.
- `<div class="forms">` lists the headword's principal forms with their
  tags, for display. It is not the inflection table, and the full set of
  forms is in `.syn`.
  - At most 12 forms, each with at most 4 tags.
  - The principal parts come first (plural, feminine, comparative,
    infinitive, participles, the base case…), then the first of the
    rest, in wiktextract's order.
  - The panel finds the form read in this list, to say "from
    *caminetti*, plural".
  - A form the list does not name is still found through `.syn`. It is
    said without tags, unless its own entry names the lemma in a
    `form-of` paragraph, which carries them.
  - The full tables made the first run of `dictionary-pack-1` fail. The
    Finnish pack's `.dict` reached 2.67 GB, beyond what dictzip can hold
    (32,762 chunks of 65,000 bytes). The tool now stops with
    `PackTooLarge`, naming the pack and its largest entries, before that
    can happen.
  - Forms with a possessive suffix or a clitic are in neither the list
    nor `.syn`. These are wiktextract's tags `possessive`,
    `singular-possessive`, `plural-possessive`, `clitic`, `enclitic` and
    `proclitic`. A possessive pronoun or determiner (tagged `determiner`,
    `pronoun`, `with-noun`, `without-noun`, `possessive-substantive`) is
    not one, and stays.
- `<i>`, `<b>` and the elements above are the whole grammar. The engine's
  parser reads anything else as text.

## The engine — `lib/src/dictionary/`

A new module (added to the layout in `AGENTS.md`).

- `stardict_ifo.dart`, `stardict_reader.dart`: the `.ifo` header, the
  `.idx` entries (32- or 64-bit offsets, `idxoffsetbits`) and the `.syn`
  forms; written by hand, as hunspell's and Tesseract's bindings were,
  with no dependency (`dictd_reader` and `dictzip_reader` on pub.dev are
  GPL-3; `dict_reader` is MIT and may be measured against).
- `dictzip.dart`: random access into `.dict.dz` — the gzip header's `RA`
  field lists the chunks, each inflated alone (`ZLibDecoder(raw: true)`).
- `dictionary_index.dart`: the sidecar. The smallest that serves a binary
  search over the pack's own sorted keys — a table of each key's offset
  in a normalized copy of the keys, a few megabytes for a million
  entries — is tried first, measured on the English pack (a perf test in
  the project's shape: the number printed, the bar behind `NIMAN_PERF`);
  SQLite only if the measurement asks for it. Either way the sidecar is
  rebuilt from the pack's files and nothing else.
- `dictionary_worker.dart`: one long-lived isolate holding the open files,
  as the OCR's worker does; a look-up is a message, and the UI isolate
  never touches the disk. The same look-up is cached in memory while the
  panel is open.
- `lookup_term.dart`: the candidates for a selection, tried in order
  until one is found:
  1. the text cleaned: punctuation and typographic quotes trimmed, soft
     hyphens and a PDF's ligatures (`ﬁ` → `fi`) undone, a word hyphenated
     across a line joined (`cam-␤mino` → `cammino`), NFC;
  2. the elisions of the languages that have them (Italian, French,
     Catalan): `dell'acqua` → `acqua`, `l'homme` → `homme`;
  3. the term exact, then lowercased — Unicode lowercasing with the
     Turkish dotted and dotless *i* handled for `tr`;
  4. the `.syn` forms: `caminetti` → `caminetto`, `andasse` → `andare`;
  5. nothing found: the nearest keys by prefix, *Did you mean*.
- `dictionary_language.dart`: decision 10, from the surface's own
  knowledge, and the per-file choice for a PDF kept with the app's
  settings.
- `dictionary_catalog.dart` (generated by `tool/dictionary_catalog.dart`)
  and `dictionary_pack.dart` (`Downloadable`); `dictionary_installation.dart`
  reads what `<support>/dictionary/` holds, off the UI isolate.
- `dictionary_entry.dart`: what the panel draws — headword, form found,
  language, senses by part of speech with examples, forms, licence.

**Scale.** A look-up is a binary search and a chunk read: no scan, at any
size. The sidecar is built once per pack, on an isolate, with progress.
Chinese and Japanese do not separate words with spaces: the word a
long-press selects is the text engine's word boundary (ICU), and the
whole-selection-first rule (decision 11) lets a reader drag over a longer
word; Japanese conjugations reach their lemma only through the forms the
pipeline carries, measured in phase 2.

### As built (#1380, 2026-11-27)

**The facade is `DictionaryService(directory:)`.** Its calls:
- `lookUp(selection, language)` returns a `DictionaryResult` and never
  throws for a pack. The result's outcome is *found*, *not found*, *no
  pack* or *unavailable*, and it carries the candidate that matched, the
  entries and the suggestions.
- `installedPacks()`, `packFor(language)` and `prepare(language)`, which
  builds a pack's index and opens it, for after a download.
- `forget(packId)`, for a pack that was replaced or removed.
- `indexProgress`, a stream reporting how far an index build has got.
- `dispose()`, which closes the files first, so Windows can delete the
  folder.

The files differ from the list above: `stardict_idx.dart`,
`stardict_syn.dart` and `dictzip_file.dart`.

**The sidecar, `<id>.niman-index`, needed no SQLite.**
- **Keys:** every `.idx` headword and `.syn` form, NFC, case kept, sorted
  in byte order. Each key's value is its entry and whether it came from
  `.syn`.
- **Layout:**
  - a 96-byte header: the format, the counts, and the size and mtime of
    each pack file;
  - an entry table of offset and size, so a look-up never reads the
    `.idx`;
  - in memory, the first key of every 64-key block;
  - the blocks themselves, front-coded.
- **A look-up** is a binary search over the in-memory keys, one block
  read, one entry-table read and one or two dictzip chunks.
- **A rebuild** happens when a stamp differs or the file is damaged. The
  build writes to a temporary file and renames it, and a rebuild is
  byte-identical.

**Measured** on a Windows 11 desktop, under the test runner's JIT, with a
synthetic pack of 1,000,000 headwords and 1,000,000 forms
(`test/perf/dictionary_lookup_perf_test.dart`):

| Measure | Result |
|---|---|
| Sidecar build | 1.1 s, about 45 MB of memory |
| Sidecar size | 27.6 MB (13.8 bytes per key) |
| Opening the pack in the worker | 20 ms |
| Look-up of a headword | median 0.38 ms, p99 1.75 ms |
| Look-up through a form | median 0.34 ms, p99 1.42 ms |
| A miss, with the nearest keys | median 0.30 ms, p99 1.0 ms |

`NIMAN_PERF=1` holds the build to 30 s and a look-up to a 2 ms median and
a 10 ms p99. The English pack (about 5 million keys) is still to be
measured on a phone.

**The candidates go beyond the list above:**
- a capitalized form after the lowercase one, so *POLISH* finds *Polish*
  and a German noun in capitals is found;
- a word hyphenated at a line's end, tried joined, then as written
  (*well-known*);
- the raw text last, for headwords with punctuation (*etc.*);
- typographic apostrophes straightened, and the Greek final sigma handled;
- a selection longer than eight words is not tried whole.

**Other details:**
- **NFC** is composed without a dependency, from a table of 781 pairs
  generated from Python's `unicodedata`. It covers the Latin, Greek,
  Cyrillic and Vietnamese ranges; Hangul and Indic marks are left as
  they are.
- **Limits:** offsets and sizes are 32-bit, so a pack whose `.dict`
  passes 4 GB is refused.
- **The cache** of recent results lives in the service, on the UI side,
  not in the worker.

**The two halves meet** in `test/unit/dictionary/pack_round_trip_test.dart`:
packs the pipeline builds from the wiktextract sample, looked up by the
engine.

## The pipeline — `tool/dictionary_pack.dart`

- Reads wiktextract JSONL as a stream (the English edition's 24.8 GB never
  in memory), keeps the entries of the languages it is building, and
  writes each pack: entries in the HTML subset of decision 15, sorted as
  StarDict sorts, the forms into `.syn`, compressed with dictzip.
- Per own-edition language, merges that edition's entries with the
  English edition's forms for the same language where its own lack them.
- Reports per pack: entries, senses, forms, size, and the own edition's
  coverage against the English one — the numbers the bar of *The packs*
  is set from.
- Runs in `.github/workflows/dictionary-pack.yml` on a
  `dictionary-pack-N` tag, publishing every pack on that prerelease, and
  writes the catalog the app pins. `AGENTS.md`'s *Release* section names
  the tag beside `ocr-engine-N`.
- A small sample of the extraction is a test fixture, so the pipeline is
  tested without the dumps.

### As built (#1381, 2026-11-27)

**Running it:**

```
dart run tool/dictionary_pack.dart --out build/dictionary --work <spill> \
  --english raw-wiktextract-data.jsonl.gz \
  --edition it=it-extract.jsonl.gz [--edition fr=… …] \
  [--languages en,it,…] [--memory 2048] [--examples 2] [--no-dictzip]
dart run tool/dictionary_catalog.dart build/dictionary dictionary-pack-1
```

- A language given with `--edition` is built from its own edition, then
  completed with the English edition's forms. Every other language is
  glossed in English from the one pass over the English edition.
- Without `--languages`, all 35 packs are built.

**Memory.**
- A regular expression drops the lines of languages not being built
  before any JSON is decoded.
- Rendered entries go into an external merge sort
  (`tool/dictionary_pack/external_sorter.dart`), one sorter per language
  under one shared `--memory` budget. When the budget is exceeded, the
  fullest sorter spills a sorted run to disk.
- The pack is written by a k-way merge of those runs. The merge also joins
  a headword's parts of speech into one entry.
- No set of headwords is ever held. The `.syn` records are sorted the same
  way, then joined against a spilled list of headword keys to drop the
  forms that are themselves headwords.
- On a synthetic dump of 600,000 entries in 4 languages with
  `--memory 64`, the process peaked near 300 MB. The real English dump has
  not been run yet.

**dictzip, in pure Dart.**
- Each 58,315-byte chunk is compressed by a fresh `RawZLibFilter`. Its
  sync flush, starting from an empty window, ends exactly as a full flush
  does.
- A final empty block closes the stream, so `gzip` and `ZLibDecoder` read
  the whole file, and each chunk also inflates on its own (both tested).
- The chunk size grows if a pack would need more than 32,762 chunks.
- `dictunzip` itself is checked in the workflow, as a warning only.

**What is published.** One gzipped flat ustar, `niman-<code>.tar.gz`, per
pack, holding the four files. It was an uncompressed `.tar` until the first
real build's sizes. The app unpacks it through a streaming gzip decoder,
one chunk at a time, and drains the stream past the tar's end so the gzip
checksum is checked.
- one `Downloadable` and one SHA-256 per language;
- it unpacks as a stream, with no central directory to seek to;
- the prerelease also carries `SHA256SUMS`.

**The workflow.**
- One job builds, checks and publishes, so the archives never pass
  through an artifact. This differs from `ocr-engine.yml`'s two jobs.
- It frees the runner's preinstalled toolchains for disk, downloads the
  English dump and the 12 other own editions, and builds the 35 packs.
- Not yet verified on a real run:
  - the URLs of the other editions (inferred from kaikki's page);
  - the download time and the disk peak;
  - `--memory 2048` against the runner's RAM.

**What the packs keep:**
- **Examples:** at most two per sense; quotations, examples over 240
  characters and example translations are left out (the grammar has no
  place for a translation).
- **Sub-senses:** of a sub-sense's `glosses`, only the last, its own.
- **`data-tags`:** always written, even empty.
- **The form-of paragraph:** its `form-of` tag is dropped, since the
  element says it already.
- **Chinese:** `zh` also takes the English edition's `cmn` (Mandarin)
  entries.
- **Serbo-Croatian:** a Cyrillic headword gains its Latin spelling as a
  form. Cyrillic to Latin is exact. The reverse is ambiguous (*nj*, *lj*,
  *dž*), and a wrong key could reach the wrong lemma, so a Latin headword
  reaches the Cyrillic script only through Wiktionary's own pages.
  - When both scripts are headwords that list each other as forms, a
    look-up returns both entries. The panel (#1383) shows them as one.

**What the schema turned up.**
- The other editions carry `raw_tags` on senses and forms; the English
  edition's documented schema does not.
- In the it, ja and nl editions, `form_of` carries alternative spellings
  too.
- **Gender:** in the other editions it is in the top-level `tags`. In the
  English edition it is only in the `head_templates` expansion, which is
  parsed for it.
- The English edition's form bookkeeping (`table-tags`,
  `inflection-template`, placeholders) is filtered out.

**Still open:** the bar an own edition must meet, and every size. The
reports give each own edition's `coverage` against the English edition,
`senseRatio` and `sensesPerHeadword`. The first real run sets both, and
this record is updated with them.

## Settings → Dictionaries — as built (#1382, 2026-11-27)

**The catalog.**
- `lib/src/dictionary/dictionary_catalog.dart` is the generator's own
  output. It holds an empty list, with the tag `none`, until the first
  `dictionary-pack-N`.
- `tool/dictionary_catalog.dart --empty` writes that empty form. Without
  the flag, an empty folder is refused. The first real run overwrites the
  file.
- Everything reads the catalog through `dictionaryCatalogProvider`, so a
  test overrides it with a fake one.
- With the catalog empty, the area says in one line that dictionaries are
  not available yet.

**The providers:**
- `dictionaryDirectoryProvider`: `<support>/dictionary`;
- `dictionaryServiceProvider`: the one `DictionaryService`, disposed with
  the app;
- `dictionaryInstallationProvider`: long-lived, as the OCR's is. A
  download keeps running when the page closes.

**Installing a pack.**
- `DictionaryPack` is the `Downloadable` for a pack's `.tar`, checked by
  its size and SHA-256.
- `TarUnpacker` is a strict ustar reader that streams the archive and
  holds none of it. It requires flat names, valid checksums and the end
  marker.
- `DictionaryDisk` does the file work on isolates:
  - the pack is unpacked into a hidden `.<id>.unpacking` folder, its four
    files are checked, then the folder is renamed and the `.tar` deleted;
  - a removal first renames the pack to `.<id>.removing`, so a file
    Windows holds open leaves the pack whole;
  - leftovers are swept at the start;
  - a `.tar` that downloaded whole is finished on the next load.
- Then `forget` and `prepare` build the index, with its progress on the
  pack's row.

**The area.**
- It is registered as a core area, with no `LibraryFeature`, and the
  settings search finds it.
- The rows reuse the OCR's `DownloadTile`, so deleting is the outline
  delete icon with a confirmation, not a *Remove* button.
- A pack being downloaded keeps its place among the installed ones.
- Each language is named in its own language (`AppStrings.languageName`).
  The Serbo-Croatian pack is *Srpskohrvatski*, and its row lists
  Hrvatski, Српски and Bosanski.
- **The search** matches the native name, the English name and the code,
  as the OCR's does. The app has no table of language names in the UI's
  language, so *tedesco* does not find *Deutsch*.
- **Strings:** 21, in all 37 locales. The translations are machine-made,
  not checked by native readers.

**A pack whose index cannot be built says so.**
- `DictionaryService.prepare` returns a `DictionaryPrepareResult`
  (*ready*, *no pack* or *failed*, with the reason) instead of swallowing
  the failure.
- The installation keeps that failure per pack, and the pack's row shows
  it with *Retry* and delete.
- At load, every usable pack without an index is prepared, so a failure
  shows again after a restart.
- A pack that cannot be opened gives a clean *unavailable* look-up
  instead of an unhandled error.

**Startup.** The installation is read the first time something needs it.
The panel (#1383) reads it early, so a pack downloaded in an earlier
session is finished before the first look-up.

## The surfaces

- **`ui/dictionary_lookup_flow.dart`**: from a selection (text, language,
  anchor) to the panel, taking explicit arguments. `epub_pane_state`,
  `pdf_document_view_state`, the read view, the OCR Text pane, the OCR
  line menu and `editor_context_menu` only wire it in.
- **`ui/dictionary_panel.dart`** (the content), with the phone's sheet and
  the desktop's panel around it; **`ui/settings_dictionaries.dart`**.
- **Books, the read view, the OCR Text pane**: a `ReadSelectionAction`.
- **PDFs**: `_selectionMenu` adds it after Annotate; the pointer's menu
  draws it with its shortcut.
- **A scan's line**: `_lineMenu` gains it first (decision 13).
- **The editor**: an entry in the word's group of the context menu, for
  the selection or the word at the caret, as the spelling's entries are.
- Icons are outline; nothing appears or disappears in a row as a state
  changes.

### As built (#1383, 2026-11-30)

**Where the code is.**
- **`ui/dictionary_lookup_flow.dart`** opens the sheet or the popup.
- **`ui/dictionary_panel.dart`** and **`ui/dictionary_panel/`** hold the
  content:
  - the entry;
  - the states (loading, not found, nearby, no pack, unavailable);
  - the language chooser;
  - the popup's placement;
  - the grammar's names: wiktextract's part-of-speech codes and common
    tags in the UI language, the raw tag as the fallback.
- **`ui/dictionary_look_up_action.dart`** builds the one
  `ReadSelectionAction`. **`ui/pdf_look_up.dart`** holds the PDF's menu
  item, its key and the file's language.
- `ReadSelectionAction` is now a class with an optional shortcut, and a
  `ReadSelection` carries its anchor.

**The menus.**
- In a book, *Significato* is first and *Read aloud from here* second.
- It is the only action in the OCR Text pane.
- In a PDF it comes after Annotate, and stands alone outside a library.
- **A note's read pane is not selectable today** (`NoteReadPane` passes no
  selection actions). So "the read view" of this record means the book
  and the OCR Text pane. Making a note's read pane selectable is a
  decision of its own.

**The key.** Ctrl+D (⌘D on a Mac).
- The pointer's menu writes it at the row's end: `ContextMenuRow` gained
  an optional shortcut.
- *Keyboard shortcuts* lists it, read-only, under *Reading books and
  PDFs*, and drops it while a command holds the key.

**Nearby entries.** A found look-up also returns the keys near its first
entry, leaving out the headwords, the form read and the entry's forms.
This is an engine change made in this phase. Each nearby entry looks
itself up, with a way back.

**Annotate with the definition** opens the annotation flow with the
definition as its text. Where the surface cannot annotate, it is disabled,
not hidden.

**The language of a PDF** is an optional `language` in the file's entry of
`<library>/.niman/reading.json`.
- It is the file's, so it follows the file when it is moved, and syncs.
- `ReadingPositions.setLanguage` leaves the place and its time alone.
- `mergeReadingJson` keeps the winning entry's language, else the other
  side's.
- An entry holding only a language reads as no place, and old files read
  as before.
- A PDF outside a library keeps its choice while its view lives.

**Startup.** `LibraryHome.build` reads `dictionaryInstallationProvider`
where `ocrInstallationProvider` is read. A pack downloaded in an earlier
session is unpacked and indexed before the first look-up.

**The panel on the desktop closes on a click outside.** So selecting
another word with the panel open closes it first, and a new *Significato*
opens it again. The in-place update of decision 8 still works, but only
from the key.

**Strings:** 22, plus the grammar's 54 names, in all 37 locales. They are
machine-translated and await a check by native readers.

### As built: a scan's line (#1384, 2026-11-30)

**The menu.** The line's menu moved out of the PDF view into
`ui/pdf_line_menu.dart`. *Significato* comes first in it, and is greyed
when the line has no letters. `PdfLookUp.lookUpLine` uses the file's
language, as a selection does. *Annotate with the definition* annotates
the line: its page, with its text as the quote.

**Cutting the line into words.** `dictionary/line_words.dart` does it.
- A word is letters, marks and digits, kept together across an
  apostrophe, a hyphen or a soft hyphen (*dell'acqua*, *porta-lettere*).
- A hyphen at the line's end stays with its word. The engine trims it, so
  *cam-* does not find *cammino*: joining it to the next line would need
  a neighbouring line the pane does not have.
- Tokens with no letter are dropped.
- Han script gives one chip per character, and a kana run stays whole.
  Chinese loses its words of several characters this way. ICU word
  boundaries or per-word boxes would be the real fix.

**The word under the tap.** `OcrLineTap` carries the tap's point, the
line's box in window coordinates (zoom included) and the fraction along
it.
- The fraction becomes a place along the text by estimated widths:
  - 0.5 for *i*, *l* and punctuation;
  - 1.5 for *m* and *w*;
  - 1.2 for capitals;
  - 0.55 for a space;
  - 2 for full-width CJK.
- The word containing that place is chosen; between two words, the nearer
  one.
- Counting characters instead would pick the wrong word in a
  proportional face, and a test pins such a case.

**The chips.** `dictionary_panel/word_chips.dart` draws them as choice
chips without a check mark, above the entry, on the phone's sheet and the
desktop's popup alike.
- They wrap over up to three rows, then scroll, keeping the chosen one in
  view.
- No chip moves when another is chosen (tested).
- A chip starts a new look-up and clears the way back.

**The popup is anchored on the line's box**, so it sits under the line.

### As built: the editor (#1385, 2026-11-30)

**Where the code is.** `ui/note_look_up.dart` (`NoteLookUp`) holds the
wiring: the menu entry, the key and the call to the look-up flow. The note
view and the source pane only wire it in. There is one editor today, the
source surface.

**The menu.**
- *Significato* is the menu's `word` action. It is drawn with the
  spelling's entries, above *Format ›* and the clipboard, with its key
  written beside it.
- On a phone's bar it follows the spelling, before the table's and the
  structure's entries. With no word it stays there, dimmed, and a tap
  shows a hint (`lookUpSelectWord`, the one new string).

**What is looked up.**
- With a selection: its first 200 characters, if they hold a letter.
- With none: the word under the caret, found by `spellWordSpanAt`, the
  same rule the spelling's entries use.
- Neither: the entry is disabled.

**The rest.**
- **The anchor** is built from `MarkdownSourceViewState.caretRectAt`.
- **The language** is the library's first spelling language, else the
  UI's.
- **Annotate** is disabled, since a note has no passage to annotate.
  *Copy* works.
- **The key** is Ctrl+D (⌘D on a Mac), `editorLookUpShortcut()`. It is on
  only while no app command and no formatting action holds it, and it is
  listed under *In the editor* in *Keyboard shortcuts*.

**Not built:** *Insert the definition* in the note, which this record
never asked for; it is left as an open question.

## Not now (#1386)

- **Flashcards**: *Create a flashcard* adding `- word :: definition` to a
  `type: flashcard` note of the book (`deck: Vocabulary/<book>`), which is
  then also the history of the words looked up, on disk. Decided for a
  later round.
- **Importing StarDict or dictd files**, the **systems' dictionaries**
  (macOS Dictionary Services and Look Up, iOS's reference library, Android
  apps by `PROCESS_TEXT` or the ColorDict intent, a Linux `dictd`), and
  **online look-up**: each a decision of its own, on top of the packs.
- **Per-word boxes on scans**, for a tap that needs no chips.
- **A paragraph's own `xml:lang`** in a book, finer than `dc:language`.

## Phases

Each phase lands on Android, Linux, Windows, macOS and iOS together.

| Phase | What | Size |
|---|---|---|
| 1 (#1380) | The engine: StarDict, dictzip, the sidecar index and its perf test, the worker, the candidates; no UI | L |
| 2 (#1381) | The pipeline, the workflow and the first `dictionary-pack-1`; the catalog; the bar for own editions and the measured sizes written back here | L |
| 3 (#1382) | Settings → Dictionaries: the catalog, download, removal, the PDF language note | M |
| 4 (#1383) | The panel and the flow; *Significato* in books (first on a phone), the read view, the OCR Text pane and PDFs; the language and its chip; *Copy*, *Annotate with the definition*; no definition, no pack | L |
| 5 (#1384) | A scan's line: the menu entry and the chips | M |
| 6 (#1385) | The editor's context menu | S |

Phases 1 and 2 can run side by side (the pipeline's test fixture is a
small pack for the engine's tests); 3 needs 1 and 2; 4 needs 1 and 3; 5
and 6 need 4. The user guide changes with the phase that changes what a
user sees: `organization.md` beside *Annotating* and *Highlighting a PDF
or a book*, `settings.md` for the area, `text-recognition.md` for a
scan's line, `editing.md` for the editor's menu, and `platforms.md`,
which says the feature is the same on all five.

## Risks

- **The own editions are "work in progress"**: one may be thin or
  mis-parsed. The bar of *The packs* is the answer, and English glosses the
  fallback.
- **The English pack's size** on a phone; cut as *The packs* says, and
  measured.
- **CI time and disk**: the English edition is 2.9 GB to download and
  stream on a hosted runner; the workflow runs on a tag only, never on a
  PR.
- **Wiktionary's sort and ours**: StarDict sorts with its own comparison,
  and a key out of order breaks a binary search; the pipeline writes the
  order the engine searches, and a test checks every key is found.
- **CC BY-SA's share-alike** binds the packs, not the app; the packs stay
  separate files with their notice.
