# Snowball stemmer vocabularies

Test data for the Snowball stemmers in `lib/src/search/tokens/`
(`test/unit/snowball_stemmers_test.dart`), taken from the Snowball project's
official test vocabularies:

- Source: https://github.com/snowballstem/snowball-data (branch `main`),
  commit `3b58b80887394b1edfa46b1c8c7f4b393b1b7aca`.
- Files: `<language>/voc.txt` (words) and `<language>/output.txt` (the stem the
  reference stemmer gives each word, line for line), for `italian`, `english`,
  `french`, `german`, `spanish` and `portuguese`.
- Here: every fifth line of each file (lines 1, 6, 11, ... of the original),
  words and stems kept aligned. The test requires every one of them. The whole
  files are not committed; `NIMAN_SNOWBALL_DATA=<folder>` runs the test over
  them, from a folder that holds one folder per language with the two original
  files.

The Italian and French `voc.txt` also carry word lists the project extracted
from Wikipedia dumps (words only; Wikipedia is licensed under
https://creativecommons.org/licenses/by-sa/3.0/), as the `COPYING` file of
those two folders in the source repository says.

## Licence

The data is licensed as the source repository's `COPYING` says:

```
Except where noted otherwise by a COPYING file in the subdirectory, the files
in this distribution are licensed as follows:

Copyright (c) 2001, Dr Martin Porter
Copyright (c) 2004,2005, Richard Boulton
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

  1. Redistributions of source code must retain the above copyright notice,
     this list of conditions and the following disclaimer.
  2. Redistributions in binary form must reproduce the above copyright notice,
     this list of conditions and the following disclaimer in the documentation
     and/or other materials provided with the distribution.
  3. Neither the name of the Snowball project nor the names of its contributors
     may be used to endorse or promote products derived from this software
     without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```
