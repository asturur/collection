#!/bin/bash
# build.sh - Capcom vs. SNK Pro, gibletto's port of the NAOMI game, for Pinedra's package as
# gibletto releases it: as ports/mvc2/build.sh, with the cvspro release.
#
#     ports/cvspro/build.sh WORKDIR
#
# Out: WORKDIR/cvspro-mister/ with VERSION and source.txt.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
W=$(cd "$1" && pwd)
NAME=cvspro REPO=gibletto/cvs-naomi-dc
V=$(cat "$HERE/VERSION")
SHA=338f3a4e72a8e94b3bb2e5176ee3f4498d37da8cccfa75ee6bf1aa4ab3e19816      # cvspro-mister-1.1.0.tar.gz
. "$HERE/../mvc2/fetch.sh"
