#!/usr/bin/env bash
# Checks that the extension is valid Ruby 2.7 (SketchUp 2022) and avoids Ruby 3 methods.
# Needs: gem install parser
set -u
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r f; do
  if ! ruby-parse --27 "$f" >/dev/null 2>/tmp/rp_err; then
    echo "SYNTAX (Ruby 2.7) $f"; head -3 /tmp/rp_err; fail=1
  fi
done < <(find extension -name '*.rb')
if grep -rnE '\.except\(|\.intersect\?|ceildiv|Data\.define|\bit\.[a-z_]+|\.filter_map\b.*\bit\b' extension --include=*.rb; then
  echo "Ruby 3-only method found above"; fail=1
fi
[ $fail -eq 0 ] && echo "Ruby 2.7 check: OK"
exit $fail
