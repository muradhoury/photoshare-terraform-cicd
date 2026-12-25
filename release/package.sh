#!/bin/bash
set -euo pipefail
[[ "$1" =~ ^[0-9a-f]{40}$ ]]
mkdir bundle
cp -R release/{site,hooks,appspec.yml} bundle/
printf '%s\n' "$1" > bundle/site/version.txt
sed "s/__VERSION__/$1/g" release/site/index.html > bundle/site/index.html
if [[ -f release/drill.fail ]]; then touch bundle/site/drill.fail; fi
chmod 755 bundle/hooks/*.sh
