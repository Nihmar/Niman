#!/usr/bin/env bash
# Which test files a CI job runs, one path a line:
#
#   scripts/ci-tests.sh shard I N   part I (from 1) of the suite cut in N
#   scripts/ci-tests.sh bundle I N  the same part, most of it loaded together:
#                                   writes test/bundle/ and lists what to run
#   scripts/ci-tests.sh mac         the tests a Mac can answer differently
#
# Not flutter's own --total-shards: that one loads every file in every shard
# and shares out the cases inside it, and loading is what costs here.
set -euo pipefail
cd "$(dirname "$0")/.."

suite() {
  find test -path "$bundles" -prune -o -name '*_test.dart' -print | LC_ALL=C sort
}

# Every Nth file, so each folder is spread over all the parts.
shard() { suite | awk -v part="$1" -v parts="$2" 'NR % parts == part - 1'; }

check_part() {
  if ! [ "$1" -ge 1 ] || ! [ "$1" -le "$2" ]; then
    echo "error: part $1 of $2" >&2
    exit 2
  fi
}

# Where the bundles are written: gitignored, made again by every run.
bundles='test/bundle'

# How many files a bundle loads.
bundle_size=30

# The files that have to be loaded alone: a measure, which a neighbour's
# memory and time would change; an annotation, which counts for the file it
# heads; a golden, looked for beside the file that runs; HTTP overrides, which
# are the whole isolate's.
alone='^@|matchesGoldenFile|HttpOverrides'

# The widget binding is the whole isolate's too, and answers every HTTP
# request itself: the files that start it are kept from the ones that do not.
binding='testWidgets\(|ensureInitialized\('

# Reads paths and prints the ones that start the binding, by themselves or
# through a helper they import.
starts_binding() {
  local all helpers names more
  all="$(cat)"
  helpers="$(find test -path "$bundles" -prune -o -name '*.dart' \
    ! -name '*_test.dart' -print | xargs grep -lE "$binding" || true)"
  names="$binding"
  while [ -n "$helpers" ]; do
    names="$names|$(echo "$helpers" | sed 's#.*/##; s/[.]/[.]/g' | sort -u |
      sed "s#.*#^(import|export) .*[/']&'#" | paste -sd '|' -)"
    more="$(find test -path "$bundles" -prune -o -name '*.dart' \
      ! -name '*_test.dart' -print | xargs grep -lE "$names" || true)"
    [ "$more" = "$helpers" ] && break
    helpers="$more"
  done
  echo "$all" | xargs grep -lE "$names" || true
}

# Reads paths and writes bundles named after $1, printing their paths. Each
# file is a group with its path, so a failure still says where it is. A
# "plain" bundle stops at a file that starts the binding, and names it.
write_bundles() {
  awk -v name="$1" -v dir="$bundles" -v size="$bundle_size" '
    { path[NR] = $0 }
    END {
      count = int((NR + size - 1) / size)
      for (b = 1; b <= count; b++) {
        out = dir "/" name "_" b "_test.dart"
        if (name == "plain")
          print "import \047package:flutter/foundation.dart\047;" > out
        print "import \047package:flutter_test/flutter_test.dart\047;" > out
        for (i = b; i <= NR; i += count)
          print "import \047../" substr(path[i], 6) "\047 as t" i ";" > out
        print "void main() {" > out
        for (i = b; i <= NR; i += count) {
          print "  group(\047" path[i] "\047, t" i ".main);" > out
          if (name == "plain")
            print "  noBinding(\047" path[i] "\047);" > out
        }
        print "}" > out
        if (name == "plain")
          print "void noBinding(String path) {\n" \
            "  if (BindingBase.debugBindingType() == null) return;\n" \
            "  throw StateError(\047$path starts the widget binding: " \
            "scripts/ci-tests.sh has to know it\047);\n}" > out
        close(out)
        print out
      }
    }'
}

case "${1:-}" in
  shard)
    part="${2:?which part, from 1}"
    parts="${3:?how many parts}"
    check_part "$part" "$parts"
    shard "$part" "$parts"
    ;;
  bundle)
    part="${2:?which part, from 1}"
    parts="${3:?how many parts}"
    check_part "$part" "$parts"
    rm -rf "$bundles"
    mkdir -p "$bundles"
    files="$(shard "$part" "$parts")"
    # grep answers 1 when nothing matches, which is no error here.
    apart="$( (echo "$files" | grep '^test/perf/'
      echo "$files" | xargs grep -lE "$alone") | LC_ALL=C sort -u || true)"
    rest="$(comm -23 <(echo "$files" | LC_ALL=C sort) <(echo "$apart"))"
    widgets="$(echo "$rest" | starts_binding | LC_ALL=C sort)"
    plain="$(comm -23 <(echo "$rest") <(echo "$widgets"))"
    if [ -n "$apart" ]; then echo "$apart"; fi
    if [ -n "$plain" ]; then echo "$plain" | write_bundles plain; fi
    if [ -n "$widgets" ]; then echo "$widgets" | write_bundles widgets; fi
    ;;
  mac)
    # A test that names the Mac, or asks which system it runs on, and one
    # that says why it belongs there: a `// On a Mac: <why>` line.
    grep -rlE --include='*_test.dart' \
      'macOS|MacOS|Apple|operatingSystem|^// On a Mac: ' test | LC_ALL=C sort
    ;;
  *)
    echo "usage: $0 shard I N | bundle I N | mac" >&2
    exit 2
    ;;
esac
