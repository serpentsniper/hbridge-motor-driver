#!/usr/bin/env sh
# Regenerate every image in Images/ from the v4 KiCad project.
# Written against kicad-cli 10.0.3.
set -eu

KICAD_CLI="${KICAD_CLI:-$HOME/AppData/Local/Programs/KiCad/10.0/bin/kicad-cli.exe}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/Hardware/HBridge-v4"
OUT="$ROOT/Images"

command -v "$KICAD_CLI" >/dev/null 2>&1 || [ -x "$KICAD_CLI" ] || {
	echo "kicad-cli not found at $KICAD_CLI. Set KICAD_CLI to its path." >&2
	exit 1
}

mkdir -p "$OUT/sch"

"$KICAD_CLI" sch export pdf -o "$OUT/schematic.pdf" "$SRC/HBridge.kicad_sch"
"$KICAD_CLI" sch export svg --exclude-drawing-sheet -o "$OUT/sch" "$SRC/HBridge.kicad_sch"

"$KICAD_CLI" pcb render -o "$OUT/pcb_top.png" --side top --zoom 0.9 \
	-w 1600 --height 1200 --background opaque --quality high "$SRC/HBridge.kicad_pcb"
"$KICAD_CLI" pcb render -o "$OUT/pcb_3d.png" --side top --rotate "-30,0,25" --zoom 0.85 \
	-w 1600 --height 1200 --background opaque --quality high --perspective "$SRC/HBridge.kicad_pcb"

# kicad-cli writes transparent SVGs. Add a white background so the schematics
# stay readable in GitHub dark mode.
for f in "$OUT"/sch/*.svg; do
	grep -q 'id="readme-bg"' "$f" || sed -i 's|\(viewBox="[^"]*">\)|\1\n<rect id="readme-bg" width="100%" height="100%" fill="#FFFFFF"/>|' "$f"
done

echo "Wrote images to $OUT"
