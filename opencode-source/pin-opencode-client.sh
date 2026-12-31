#!/bin/sh
# OpenChamber bundles @opencode/{client,schema,protocol} INSIDE its own npm tarball ("inBundle": true),
# so npm overrides cannot replace them — the files have to be swapped on disk. This pins the bundled
# libraries to the same version as the opencode server binary, which is what actually speaks the API.
#
# Usage: pin-opencode-client.sh <version>   (skips any package that version is not published for)
set -eu

WANT="${1:?version required}"
NEST=/opt/oc/node_modules/@openchamber/web/node_modules/@opencode
[ -d "$NEST" ] || { echo "[pin] no bundled @opencode dir at $NEST — nothing to do"; exit 0; }

TMP=/tmp/oc-pin
rm -rf "$TMP"; mkdir -p "$TMP"

for pkg in client schema protocol; do
  [ -d "$NEST/$pkg" ] || continue
  cur=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$NEST/$pkg/package.json" | head -1)
  if [ "$cur" = "$WANT" ]; then
    echo "[pin] $pkg already $WANT"
    continue
  fi
  if ! npm pack "@opencode/$pkg@$WANT" --pack-destination "$TMP" >/dev/null 2>&1; then
    echo "[pin] @opencode/$pkg@$WANT not published — keeping bundled $cur"
    continue
  fi
  rm -rf "$TMP/x"; mkdir -p "$TMP/x"
  tar -xzf "$TMP/opencode-$pkg-$WANT.tgz" -C "$TMP/x"
  rm -rf "$NEST/$pkg"
  cp -a "$TMP/x/package" "$NEST/$pkg"
  echo "[pin] swapped $pkg $cur -> $WANT"
done

rm -rf "$TMP"
for pkg in client schema protocol; do
  [ -d "$NEST/$pkg" ] && echo "[pin] final $pkg = $(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$NEST/$pkg/package.json" | head -1)"
done
