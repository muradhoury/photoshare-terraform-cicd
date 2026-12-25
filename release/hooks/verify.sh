#!/bin/bash
set -euo pipefail
url=http://127.0.0.1
dir=/var/www/html
if [[ "${1:-}" == --local ]]; then url=http://127.0.0.1:18927; dir=bundle/site; fi
expected=$(cat "$dir/version.txt")
[[ "$expected" =~ ^[0-9a-f]{40}$ ]]
page=$(curl -fsS --max-time 6 "$url/")
[[ "$page" == *"$expected"* && "$page" == *PhotoShare* ]]
curl -fsS --max-time 6 "$url/gallery.js" | grep -q selectPhotos
if [[ -f "$dir/drill.fail" ]]; then echo "Deliberate lab failure"; exit 1; fi
echo "Validated $expected"
