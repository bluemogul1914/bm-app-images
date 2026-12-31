#!/usr/bin/env bash
# Builds the OpenCode CLI from the checked-out source.
set -euo pipefail
cd /src/packages/cli
export OPENCODE_VERSION="$(bun -e 'console.log(require("/src/package.json").version)')"
echo "[build] opencode version: ${OPENCODE_VERSION}"
exec bun script/build.ts --single --skip-web-ui --skip-ripgrep
