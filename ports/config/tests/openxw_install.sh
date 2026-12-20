#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
T=$(mktemp -d "${TMPDIR:-/tmp}/openxw.XXXXXX")
trap 'rm -rf "$T"' EXIT
${CC:-cc} -O1 -w -o "$T/insttest" tests/insttest.c tr1psx.c -lpthread
mkdir -p "$T"/{tools,openxw,install/other,install/cd/{Resource,cp,mission,classic}}
cd "$T/install/cd"
touch Resource/{mainmenu,blast,sfx,speech,xwing,species,adlib,roland,gmidi,lgmusic,tlmusic,inmusic,missions,intro}.lfd
touch Resource/bwing.cft cp/{xwing,ywing,awing,bwing}{p.pnl,.int} cp/{parts,camerap}.pnl cp/{camera,film}.lfd
touch tiny.fnt micro.fnt vga.pac mission/test.xwi classic/test.xwi ../other/unused.xid
plan() { "$T/insttest" "$T" openxw openxw "$T/tools" "$@" > "$T/plan"; }
mv cp/bwing.int "$T/held"
plan
grep -q "complete 0, missing 'BWING.INT'" "$T/plan" || { cat "$T/plan"; exit 1; }
mv "$T/held" cp/bwing.int
plan install
grep -q "complete 1, missing ''" "$T/plan"
test -f "$T/openxw/RESOURCE/INTRO.LFD"
test -f "$T/openxw/CP/BWING.INT"
test -f "$T/openxw/CLASSIC/TEST.XWI"
test ! -e "$T/openxw/UNUSED.XID"
