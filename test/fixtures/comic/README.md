# Comic archive fixtures

Archives the comic reader's tests read (`test/unit/comic_*_test.dart`).

- `synthetic_comic.cbr`: RAR 5, not solid; `ComicInfo.xml` and three pages.
- `best_solid.rar`: RAR 5, solid.
- `solid_rar4.rar`: RAR 4, solid.
- `synthetic_comic.cb7`: 7z; `ComicInfo.xml` and three pages.

These four come from the test fixtures of
[koni_archive](https://github.com/zenbaku/koni_archive), MIT licence,
Copyright (c) 2026 the koni_archive authors. Their pictures are not real
pictures (a PNG signature and counting bytes), and `best_solid.rar` and
`solid_rar4.rar` hold no pictures at all.

- `real_pages.cb7`: 7z, solid, made for these tests with 7-Zip from
  `test/fakes/comic_builder.dart`'s `testPng`: three real PNGs (8x12, 16x10
  and 6x9) and a `ComicInfo.xml` for a manga with a front cover and a
  double page.
