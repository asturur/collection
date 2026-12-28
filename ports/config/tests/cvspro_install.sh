#!/bin/bash
# Capcom vs. SNK 2's and Capcom vs. SNK Pro's install rules, on made-up files: "Capcom vs. SNK" is in both names (and in
# the first game's, which neither port plays), so each game takes its own files alone. The arcade's GD-ROM and its PIC's
# zip by their MAME names; a Dreamcast disc's .gdi or .cue of Pro by its header (T-1247M) whatever its name, a .chd or
# .iso by its name; the translation patches each for its own game.
set -eu
cd "$(dirname "$0")/.."
T=$(mktemp -d "${TMPDIR:-/tmp}/cvsproinst.XXXXXX")
trap 'rm -rf "$T"' EXIT
${CC:-cc} -O1 -w -o "$T/insttest" tests/insttest.c tr1psx.c -lpthread
mkdir -p "$T/tools"
fresh() { rm -rf "$T/install" "$T/cvs2" "$T/cvspro"; mkdir -p "$T/install"; }
plan() { local g=$1; shift; "$T/insttest" "$T" "$g" "$g" "$T/tools" "$@" > "$T/plan"; }
files() { grep -q "^plan: $1 files" "$T/plan" || { echo "expected $1 files:"; cat "$T/plan"; exit 1; }; }
# a track whose first sector (raw, 2352 bytes: the data 16 bytes in) holds a disc header: PRODUCT, VERSION
track() {
    python3 -c '
import sys
h = b"SEGA SEGAKATANA SEGA ENTERPRISES".ljust(0x40) + sys.argv[2].encode().ljust(10) + sys.argv[3].encode()
open(sys.argv[1], "wb").write(bytes(16) + h.ljust(2048) + bytes(288))' "$1" "$2" "$3"
}
# a disc: FOLDER, the sheet's name, PRODUCT; three tracks
gdi() {
    mkdir -p "$1"
    printf '3\n1 0 4 2352 track01.bin 0\n2 450 0 2352 track02.raw 0\n3 45000 4 2352 track03.bin 0\n' > "$1/$2"
    touch "$1/track01.bin" "$1/track02.raw"
    track "$1/track03.bin" "$3" V1.001
}

# the arcade: each game's GD-ROM and zip, the names in any case
fresh
touch "$T/install/GDL-0004.CHD" "$T/install/cvsgd.zip" "$T/install/gdl-0007a.chd" "$T/install/gdl-0008.chd" \
      "$T/install/cvs2gd.zip"
plan cvspro install
files 2
test -f "$T/cvspro/roms/cvs/gdl-0004.chd" && test -f "$T/cvspro/roms/cvs/cvsgd.zip"
test -f "$T/install/gdl-0007a.chd" && test -f "$T/install/cvs2gd.zip"
plan cvs2 install
files 3
test -f "$T/cvs2/roms/cvs2/gdl-0007a.chd" && test -f "$T/cvs2/roms/cvs2/gdl-0008.chd" && test -f "$T/cvs2/roms/cvs2/cvs2gd.zip"

# the three games' images as .chd, and the two patches: each to its own game, the first game's stays
fresh
P="Capcom vs. SNK - Millennium Fight 2000 Pro (Japan)"
F="Capcom vs. SNK - Millennium Fight 2000 (USA)"
S="Capcom vs. SNK 2 - Millionaire Fighting 2001 (Japan)"
touch "$T/install/$P.chd" "$T/install/$F.chd" "$T/install/$S.chd" "$T/install/cvsproE.xdelta" \
      "$T/install/Capcom.vs.SNK.2.-.Millionaire.Fighting.2001.English.v1.2.dcp"
plan cvs2
files 2
plan cvspro install
files 2
test -f "$T/cvspro/disc/$P.chd" && test -f "$T/cvspro/disc/cvsproE.xdelta"
plan cvs2 install
files 2
test -f "$T/cvs2/disc/$S.chd" && test -f "$T/cvs2/disc/Capcom.vs.SNK.2.-.Millionaire.Fighting.2001.English.v1.2.dcp"
test -f "$T/install/$F.chd"

# Pro's dump as a .cue with its tracks, named as the Redump set has them
fresh
{
    printf 'REM SINGLE-DENSITY AREA\nFILE "%s (Track 1).bin" BINARY\n  TRACK 01 MODE1/2352\n    INDEX 01 00:00:00\n' "$P"
    printf 'FILE "%s (Track 2).bin" BINARY\n  TRACK 02 AUDIO\n    INDEX 00 00:00:00\n    INDEX 01 00:02:00\n' "$P"
    printf 'REM HIGH-DENSITY AREA\nFILE "%s (Track 3).bin" BINARY\n  TRACK 03 MODE1/2352\n    INDEX 01 00:00:00\n' "$P"
} > "$T/install/$P.cue"
touch "$T/install/$P (Track 1).bin" "$T/install/$P (Track 2).bin"
track "$T/install/$P (Track 3).bin" T1247M V1.001
plan cvs2
files 0
plan cvspro install
files 4
test -f "$T/cvspro/disc/$P.cue" && test -f "$T/cvspro/disc/$P (Track 1).bin" &&
    test -f "$T/cvspro/disc/$P (Track 2).bin" && test -f "$T/cvspro/disc/$P (Track 3).bin"

# a .gdi of Pro with a name that says nothing, or names the other game's: by its header. The first game's (T-1217M) and
# another game's stay
fresh
gdi "$T/install/a" disc.gdi T1247M
gdi "$T/install/first" "$F.gdi" T1217M
gdi "$T/install/other" "$P.gdi" T1211N
plan cvs2
files 0
plan cvspro install
files 4
test -f "$T/cvspro/disc/disc.gdi" && test -f "$T/cvspro/disc/track03.bin"
test -f "$T/install/first/track03.bin" && test -f "$T/install/other/$P.gdi"
fresh
gdi "$T/install/a" "Capcom vs SNK.gdi" T1247M
plan cvs2
files 0
plan cvspro
files 4

# Capcom vs. SNK 2's .gdi and tracks, beside Pro's in a folder of its own: as before
fresh
gdi "$T/install/2" "$S.gdi" T1249M
gdi "$T/install/pro" "$P.gdi" T1247M
plan cvs2 install
files 4
test -f "$T/cvs2/disc/$S.gdi" && test -f "$T/cvs2/disc/track03.bin"
plan cvspro install
files 4
test -f "$T/cvspro/disc/$P.gdi" && test -f "$T/cvspro/disc/track03.bin"
