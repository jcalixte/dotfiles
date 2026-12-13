#!/usr/bin/env bash
# Renders this skill's templates into a new macOS App project.
#
# usage: bash scaffold.sh --dir <project dir> --token <kebab> --name "<Display Name>" \
#          --executable <PascalCase> --bundle-id <dev.apoena.x> --desc "<cask desc>" \
#          --kind window|menubar [--sf-symbol <name>]
# Refuses a directory that already holds a Package.swift.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
T="$HERE/../templates"
DIR="" TOKEN="" NAME="" EXECUTABLE="" BUNDLE_ID="" DESC="" KIND="" SF_SYMBOL="sparkles"

while [ $# -gt 0 ]; do
	case "$1" in
	--dir) DIR="$2" ;;
	--token) TOKEN="$2" ;;
	--name) NAME="$2" ;;
	--executable) EXECUTABLE="$2" ;;
	--bundle-id) BUNDLE_ID="$2" ;;
	--desc) DESC="$2" ;;
	--kind) KIND="$2" ;;
	--sf-symbol) SF_SYMBOL="$2" ;;
	*) echo "! unknown argument $1" >&2; exit 1 ;;
	esac
	shift 2
done

die() { echo "! $*" >&2; exit 1; }
[ -n "$DIR" ] && [ -n "$TOKEN" ] && [ -n "$NAME" ] && [ -n "$EXECUTABLE" ] && [ -n "$BUNDLE_ID" ] &&
	[ -n "$DESC" ] && [ -n "$KIND" ] || { sed -n '2,7p' "$0" >&2; exit 1; }
[[ "$TOKEN" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || die "--token must be kebab-case, got $TOKEN"
[[ "$EXECUTABLE" =~ ^[A-Z][A-Za-z0-9]*$ ]] || die "--executable must be PascalCase with no spaces, got $EXECUTABLE"
[[ "$BUNDLE_ID" =~ ^dev\.apoena\.[a-z0-9]+$ ]] || die "--bundle-id must be dev.apoena.<lowercase>, got $BUNDLE_ID"
[[ "$NAME" =~ ^[A-Za-z0-9\ ]+$ ]] || die "--name takes letters, digits and spaces only (it becomes a path)"
case "$KIND" in window) UI=false ;; menubar) UI=true ;; *) die "--kind is window or menubar" ;; esac
# brew audit rules for desc.
[ "${#DESC}" -le 80 ] || die "--desc is ${#DESC} characters; brew audit allows 80"
[[ "$DESC" =~ ^(A|An|The)\  ]] && die "--desc must not start with an article (brew audit)"
[[ "$DESC" == *. ]] && die "--desc must not end with a period (brew audit)"
shopt -s nocasematch
[[ "$DESC" == *"$NAME"* ]] && die "--desc must not repeat the app name (brew audit)"
shopt -u nocasematch
[ ! -e "$DIR/Package.swift" ] || die "$DIR already holds a Package.swift — adopt it by hand instead"

YEAR="$(date +%Y)"
render() { # template → destination
	mkdir -p "$(dirname "$DIR/$2")"
	python3 -I - "$T/$1" "$DIR/$2" "$TOKEN" "$NAME" "$EXECUTABLE" "$BUNDLE_ID" "$DESC" "$UI" "$YEAR" "$SF_SYMBOL" <<'PY'
import sys
src, dst, token, name, exe, bid, desc, ui, year, sf = sys.argv[1:]
text = open(src).read()
for key, value in {"TOKEN": token, "NAME": name, "EXECUTABLE": exe, "BUNDLE_ID": bid,
                   "DESC": desc, "LS_UI_ELEMENT": ui, "YEAR": year, "SF_SYMBOL": sf}.items():
    text = text.replace("{{" + key + "}}", value)
open(dst, "w").write(text)
PY
}

render Package.swift Package.swift
render Info.plist Resources/Info.plist
render "App.$KIND.swift" "Sources/$EXECUTABLE/${EXECUTABLE}App.swift"
render AppInfo.swift "Sources/${EXECUTABLE}Core/AppInfo.swift"
render AppInfoTests.swift "Tests/${EXECUTABLE}CoreTests/AppInfoTests.swift"
render justfile justfile
render ci.yml .github/workflows/ci.yml
render cask.rb "packaging/$TOKEN.rb"
render README.md README.md
render LICENSE LICENSE
render gitignore .gitignore
render swift-format .swift-format
for s in build release publish setup-signing icon install; do
	render "scripts/$s.sh" "scripts/$s.sh"
	chmod +x "$DIR/scripts/$s.sh"
done

if grep -rn '{{[A-Z_]*}}' "$DIR" --exclude-dir=.git; then
	die "placeholders left unrendered (above)"
fi
echo "✓ $NAME scaffolded in $DIR"
