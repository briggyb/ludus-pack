#!/bin/bash
# build.sh - the ludus pack (Forum F-085, F-086).
#   bash build.sh release   run once per versionId, NOT in CI: zips pack/ into releases/ludus-modpack-<versionId>.mrpack.
#                           Commit that file. It is never rebuilt, so a published release keeps its sha256 for ever.
#   bash build.sh           the Pages workflow: publishes releases/ as committed, each under its own name, and
#                           ludus-modpack-latest.mrpack = the release named in LATEST. Nothing is rebuilt here.
# latest moves only when LATEST is edited, and LATEST is edited only after ludus runs that release (F-086).
set -Eeuo pipefail
cd "$(dirname "$0")"
V=$(jq -er .versionId pack/modrinth.index.json)
[[ $V =~ ^[A-Za-z0-9._+-]+$ ]] || { echo "FAIL: bad versionId [$V]"; exit 1; }

if [ "${1:-}" = release ]; then
  [ ! -e pack/overrides/servers.dat ] || { echo "FAIL: pack/overrides/servers.dat must not ship (it overwrites players' server lists)"; exit 1; }
  out="releases/ludus-modpack-$V.mrpack"
  [ ! -e "$out" ] || { echo "FAIL: $out exists - a release is never rebuilt; bump versionId"; exit 1; }
  mkdir -p releases
  tmp=$(mktemp -d)
  ( cd pack && find modrinth.index.json overrides -type f | LC_ALL=C sort | TZ=UTC zip -X -q -D "$tmp/pack.mrpack" -@ )
  mv "$tmp/pack.mrpack" "$out"; rmdir "$tmp"
  echo "PASS: released $V -> $out sha256 $(sha256sum "$out" | cut -d' ' -f1)"
  exit 0
fi
[ $# -eq 0 ] || { echo "usage: bash build.sh [release]"; exit 2; }

L=$(tr -d ' \r\n' < LATEST)
[ -f "releases/ludus-modpack-$L.mrpack" ] || { echo "FAIL: LATEST names $L but releases/ludus-modpack-$L.mrpack is missing"; exit 1; }
[ -f "releases/ludus-modpack-$V.mrpack" ] || { echo "FAIL: pack/ is $V but it has no release file - run 'bash build.sh release' and commit it"; exit 1; }
rm -rf _site; mkdir -p _site
cp releases/*.mrpack _site/
cp "releases/ludus-modpack-$L.mrpack" _site/ludus-modpack-latest.mrpack
echo packs.monstrouscreatures.com > _site/CNAME
S=$(sha256sum _site/ludus-modpack-latest.mrpack | cut -d' ' -f1)
{
  echo '<!doctype html><meta charset="utf-8"><title>ludus pack</title>'
  echo "<h1>ludus pack $L</h1>"
  echo '<p>In Prism Launcher: Add Instance &rarr; Import &rarr; paste'
  echo '<code>https://packs.monstrouscreatures.com/ludus-modpack-latest.mrpack</code>. Server: <code>mc.monstrouscreatures.com</code>.</p>'
  echo '<p>To update: in Prism, right-click the instance &rarr; Edit &rarr; Modrinth &rarr; paste the same URL &rarr; update. The URL never changes.</p>'
  echo "<p>latest = $L, sha256 <code>$S</code></p>"
  echo '<h2>Releases</h2><ul>'
  for f in $(ls releases/*.mrpack | LC_ALL=C sort); do
    b=$(basename "$f"); echo "<li><code>$b</code> sha256 <code>$(sha256sum "$f" | cut -d' ' -f1)</code></li>"
  done
  echo '</ul>'
} > _site/index.html
echo "PASS: published latest=$L sha256 $S; releases: $(ls releases/*.mrpack | wc -l)"
