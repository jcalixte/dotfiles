#!/usr/bin/env bash
# Writes a macOS App's icon from a Tabler outline glyph, in the soft light tile CmdTab and the
# Apoena Store use:
#
#   <project>/Resources/AppIcon.svg    the source, committed
#   <project>/Resources/AppIcon.icns   rendered by the project's scripts/icon.sh, committed
#   <tap>/icons/<token>.png            512 × 512, the card icon the Apoena Store shows
#
# usage: bash make-icon.sh --icon <tabler-name> --color <RRGGBB> --project <dir> --token <token> [--tap <dir>]
# Needs curl, rsvg-convert and python3. Runs on Linux and macOS.
set -euo pipefail

TABLER_VERSION=3.49.0
HERE="$(cd "$(dirname "$0")" && pwd)"
TAP="$HOME/projects/homebrew-tap"
ICON="" COLOR="" PROJECT="" TOKEN=""

while [ $# -gt 0 ]; do
	case "$1" in
	--icon) ICON="$2" ;;
	--color) COLOR="${2#\#}" ;;
	--project) PROJECT="$2" ;;
	--token) TOKEN="$2" ;;
	--tap) TAP="$2" ;;
	*) echo "! unknown argument $1" >&2; exit 1 ;;
	esac
	shift 2
done
[ -n "$ICON" ] && [ -n "$COLOR" ] && [ -n "$PROJECT" ] && [ -n "$TOKEN" ] || {
	sed -n '2,9p' "$0" >&2
	exit 1
}
[[ "$COLOR" =~ ^[0-9A-Fa-f]{6}$ ]] || { echo "! --color takes RRGGBB, got $COLOR" >&2; exit 1; }

# The glyph sits on #F7F5F1 → #EAE6DE; 3:1 against the darker end is the WCAG floor for graphics.
python3 -I - "$COLOR" <<'PY'
import sys
def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
ratio = (lum("F7F5F1") + 0.05) / (lum(sys.argv[1]) + 0.05)
ratio = min(ratio, (lum("EAE6DE") + 0.05) / (lum(sys.argv[1]) + 0.05))
if ratio < 3:
    sys.exit(f"! #{sys.argv[1]} reaches only {ratio:.2f}:1 on the light tile; pick a darker colour (3:1 minimum).")
PY

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
curl -fsSL -o "$WORK/glyph.svg" \
	"https://cdn.jsdelivr.net/npm/@tabler/icons@$TABLER_VERSION/icons/outline/$ICON.svg" ||
	{ echo "! No Tabler outline icon named '$ICON' (https://tabler.io/icons)." >&2; exit 1; }

# Keep the glyph's drawing elements, minus Tabler's invisible bounding-box path.
SHAPES="$(python3 -I - "$WORK/glyph.svg" <<'PY'
import re, sys
svg = open(sys.argv[1]).read()
body = re.search(r"<svg[^>]*>(.*)</svg>", svg, re.S).group(1)
shapes = re.findall(r"<(?:path|circle|rect|line|polyline|polygon|ellipse)\b[^>]*/>", body)
shapes = [s for s in shapes if 'stroke="none"' not in s]
print("\n".join("    " + s for s in shapes))
PY
)"

mkdir -p "$PROJECT/Resources"
{
	cat "$HERE/../templates/AppIcon.tile.svg"
	echo
	echo "  <!-- Tabler \"$ICON\" $TABLER_VERSION (outline, MIT), 24-unit grid scaled 21x. -->"
	echo "  <g transform=\"translate(260 260) scale(21)\" fill=\"none\" stroke=\"#$COLOR\" stroke-width=\"1.6\""
	echo "     stroke-linecap=\"round\" stroke-linejoin=\"round\">"
	echo "$SHAPES"
	echo "  </g>"
	echo "</svg>"
} >"$PROJECT/Resources/AppIcon.svg"
echo "→ $PROJECT/Resources/AppIcon.svg"

bash "$PROJECT/scripts/icon.sh"

if [ -d "$TAP/.git" ]; then
	mkdir -p "$TAP/icons"
	rsvg-convert -w 512 -h 512 "$PROJECT/Resources/AppIcon.svg" -o "$TAP/icons/$TOKEN.png"
	echo "→ $TAP/icons/$TOKEN.png"
else
	echo "! No tap checkout at $TAP, so icons/$TOKEN.png was not written. Pass --tap." >&2
fi
