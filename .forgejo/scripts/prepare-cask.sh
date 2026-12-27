#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "usage: prepare-cask.sh CASK VERSION SHA256 URL" >&2
  exit 1
fi

cask=$1
version=$2
sha256=$3
url=$4
case "$cask" in
  ''|*[!a-z0-9-]*) echo "invalid cask token: $cask" >&2; exit 1 ;;
esac
file="Casks/${cask}.rb"
[ -f "$file" ] || { echo "no such cask: $file" >&2; exit 1; }

case "$version" in
  ''|*[!a-zA-Z0-9._+-]*) echo "invalid version: $version" >&2; exit 1 ;;
esac
sha256_pattern='^[0-9a-f]{64}$'
url_pattern='^https://[a-zA-Z0-9._~:/?%+=,@&-]+$'
[[ "$sha256" =~ $sha256_pattern ]] || { echo "invalid SHA-256" >&2; exit 1; }
[[ "$url" =~ $url_pattern ]] || { echo "invalid HTTPS cask URL" >&2; exit 1; }

for field in version sha256 url; do
  [ "$(grep -c "^  ${field} \"" "$file")" -eq 1 ] \
    || { echo "expected exactly one $field stanza in $file" >&2; exit 1; }
done
escape_sed() { printf '%s' "$1" | sed 's/[\\&|]/\\&/g'; }
version=$(escape_sed "$version")
sha256=$(escape_sed "$sha256")
url=$(escape_sed "$url")
updated=$(mktemp)
trap 'rm -f "$updated"' EXIT
sed \
  -e "s|^  version \".*\"|  version \"${version}\"|" \
  -e "s|^  sha256 \".*\"|  sha256 \"${sha256}\"|" \
  -e "s|^  url \".*\"|  url \"${url}\"|" \
  "$file" > "$updated"
chmod 644 "$updated"
mv "$updated" "$file"
