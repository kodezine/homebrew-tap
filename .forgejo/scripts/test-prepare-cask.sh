#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/prepare-cask.sh"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/Casks/rustycan-demo.rb" "$tmp/Casks/rustycan-studio.rb" "$tmp/bin/curl" "$tmp/artifact" "$tmp/before"; rmdir "$tmp/Casks" "$tmp/bin" "$tmp"' EXIT
mkdir "$tmp/Casks" "$tmp/bin"
printf 'test artifact\n' > "$tmp/artifact"
export TEST_ARTIFACT="$tmp/artifact"
cat > "$tmp/bin/curl" <<'EOF'
#!/usr/bin/env bash
set -eu
while [ "$#" -gt 0 ]; do
  if [ "$1" = -o ]; then shift; cp "$TEST_ARTIFACT" "$1"; exit; fi
  shift
done
exit 1
EOF
chmod +x "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH"
cd "$tmp"

cat > Casks/rustycan-demo.rb <<'EOF'
cask "rustycan-demo" do
  version "0.0.0-rc1"
  sha256 "old"
  url "https://example.com/old.dmg"
  disable! date: "2026-12-27", because: "not yet released" # enable-on-first-stable-release
end
EOF
cp Casks/rustycan-demo.rb before
sha256=$(sha256sum artifact | cut -d ' ' -f1)
url=https://kodezine.com/downloads/v1.0.0/rustycan-demo-v1.0.0-aarch64-apple-darwin.dmg

if bash "$script" rustycan-demo 1.0.0-rc1 "$sha256" "$url" >/dev/null 2>&1; then
  echo "prerelease unexpectedly enabled Demo" >&2; exit 1
fi
cmp before Casks/rustycan-demo.rb
if bash "$script" rustycan-demo 1.0.0 "$sha256" https://example.com/other.dmg >/dev/null 2>&1; then
  echo "unexpected URL enabled Demo" >&2; exit 1
fi
cmp before Casks/rustycan-demo.rb
if bash "$script" rustycan-demo 1.0.0 "$(printf '%064d' 0)" "$url" >/dev/null 2>&1; then
  echo "incorrect checksum enabled Demo" >&2; exit 1
fi
cmp before Casks/rustycan-demo.rb
sed 's/not yet released/another reason/' before > Casks/rustycan-demo.rb
if bash "$script" rustycan-demo 1.0.0 "$sha256" "$url" >/dev/null 2>&1; then
  echo "unexpected marker enabled Demo" >&2; exit 1
fi
cp before Casks/rustycan-demo.rb
bash "$script" rustycan-demo 1.0.0 "$sha256" "$url"
grep -Fxq '  version "1.0.0"' Casks/rustycan-demo.rb
grep -Fxq "  sha256 \"$sha256\"" Casks/rustycan-demo.rb
grep -Fxq "  url \"$url\"" Casks/rustycan-demo.rb
if grep -Fq 'disable!' Casks/rustycan-demo.rb; then
  echo "stable Demo is still disabled" >&2; exit 1
fi
cp Casks/rustycan-demo.rb before
bash "$script" rustycan-demo 1.0.0 "$sha256" "$url"
cmp before Casks/rustycan-demo.rb

cat > Casks/rustycan-studio.rb <<'EOF'
cask "rustycan-studio" do
  version "0.1.0"
  sha256 "old"
  url "https://example.com/old.dmg"
  disable! date: "2026-01-01", because: "unrelated reason"
end
EOF
bash "$script" rustycan-studio 0.2.0 "$sha256" 'https://example.com/studio.dmg?one=1&two=2'
grep -Fxq '  version "0.2.0"' Casks/rustycan-studio.rb
grep -Fxq "  sha256 \"$sha256\"" Casks/rustycan-studio.rb
grep -Fxq '  url "https://example.com/studio.dmg?one=1&two=2"' Casks/rustycan-studio.rb
grep -Fxq '  disable! date: "2026-01-01", because: "unrelated reason"' Casks/rustycan-studio.rb
echo "cask update tests passed"
