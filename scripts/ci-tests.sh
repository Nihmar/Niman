#!/usr/bin/env bash
# Which test files a CI job runs, one path a line:
#
#   scripts/ci-tests.sh shard I N   part I (from 1) of the suite cut in N
#   scripts/ci-tests.sh mac         the tests a Mac can answer differently
#
# Not flutter's own --total-shards: that one loads every file in every shard
# and shares out the cases inside it, and loading is what costs here.
set -euo pipefail
cd "$(dirname "$0")/.."

suite() { find test -name '*_test.dart' | LC_ALL=C sort; }

case "${1:-}" in
  shard)
    part="${2:?which part, from 1}"
    parts="${3:?how many parts}"
    if ! [ "$part" -ge 1 ] || ! [ "$part" -le "$parts" ]; then
      echo "error: part $part of $parts" >&2
      exit 2
    fi
    # Every Nth file, so each folder is spread over all the parts.
    suite | awk -v part="$part" -v parts="$parts" 'NR % parts == part - 1'
    ;;
  mac)
    # A test that names the Mac, or asks which system it runs on, and one
    # that says why it belongs there: a `// On a Mac: <why>` line.
    grep -rlE --include='*_test.dart' \
      'macOS|MacOS|Apple|operatingSystem|^// On a Mac: ' test | LC_ALL=C sort
    ;;
  *)
    echo "usage: $0 shard I N | mac" >&2
    exit 2
    ;;
esac
