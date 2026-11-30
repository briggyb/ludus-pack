#!/bin/bash
# build.sh - builds the ludus pack from pack/ into _site/ (run by the Pages workflow; runs locally too).
#   _site/ludus-modpack-latest.mrpack     what players' Prism and ludus import
#   _site/ludus-modpack-<versionId>.mrpack the same bytes, kept per version
set -Eeuo pipefail
cd "$(dirname "$0")"
V=$(jq -er .versionId pack/modrinth.index.json)
[[ $V =~ ^[A-Za-z0-9._+-]+$ ]] || { echo "FAIL: bad versionId [$V]"; exit 1; }
[ ! -e pack/overrides/servers.dat ] || { echo "FAIL: pack/overrides/servers.dat must not ship (it overwrites players' server lists)"; exit 1; }
rm -rf _site; mkdir -p _site
( cd pack && find modrinth.index.json overrides -type f | LC_ALL=C sort | TZ=UTC zip -X -q -D "../_site/ludus-modpack-$V.mrpack" -@ )
cp "_site/ludus-modpack-$V.mrpack" _site/ludus-modpack-latest.mrpack
echo packs.monstrouscreatures.com > _site/CNAME
S=$(sha256sum _site/ludus-modpack-latest.mrpack | cut -d' ' -f1)
cat > _site/index.html <<HTML
<!doctype html><meta charset="utf-8"><title>ludus pack</title>
<h1>ludus pack $V</h1>
<p>In Prism Launcher: Add Instance &rarr; Import &rarr; paste
<code>https://packs.monstrouscreatures.com/ludus-modpack-latest.mrpack</code>. Server: <code>mc.monstrouscreatures.com</code>.</p>
<p>sha256 <code>$S</code></p>
HTML
echo "PASS: built $V sha256 $S"
