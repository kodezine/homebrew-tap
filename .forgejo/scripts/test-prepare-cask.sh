#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/prepare-cask.sh"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/Casks/example.rb" "$tmp/before"; rmdir "$tmp/Casks" "$tmp"' EXIT
mkdir "$tmp/Casks"
cd "$tmp"

cat > Casks/example.rb <<'CASK'
cask "example" do
  version "0.1.0"
  sha256 "old"
  url "https://example.com/old.dmg"
  disable! date: "2026-01-01", because: "unrelated reason"

  caveats <<~EOS
    Compare the sha256 "printed" with the url "published" for version "0.1.0".
  EOS
end
CASK
cp Casks/example.rb before
sha256=$(printf '%064d' 0 | tr 0 a)
url='https://example.com/downloads/v0.2.0/example.dmg?one=1&two=2'

reject() {
  if bash "$script" "$@" >/dev/null 2>&1; then
    echo "accepted invalid update: $*" >&2; exit 1
  fi
  cmp before Casks/example.rb
}
reject missing 0.2.0 "$sha256" "$url"
reject ../example 0.2.0 "$sha256" "$url"
reject example '0.2.0"; system "true' "$sha256" "$url"
reject example 0.2.0 "${sha256%a}" "$url"
reject example 0.2.0 "$sha256" 'http://example.com/example.dmg'
reject example 0.2.0 "$sha256" 'https://example.com/a".dmg'
reject example 0.2.0 "$sha256"

bash "$script" example 0.2.0 "$sha256" "$url"
grep -Fxq '  version "0.2.0"' Casks/example.rb
grep -Fxq "  sha256 \"$sha256\"" Casks/example.rb
grep -Fxq "  url \"$url\"" Casks/example.rb
grep -Fxq '  disable! date: "2026-01-01", because: "unrelated reason"' Casks/example.rb
grep -Fxq '    Compare the sha256 "printed" with the url "published" for version "0.1.0".' Casks/example.rb

cp Casks/example.rb before
bash "$script" example 0.2.0 "$sha256" "$url"
cmp before Casks/example.rb
echo "cask update tests passed"
