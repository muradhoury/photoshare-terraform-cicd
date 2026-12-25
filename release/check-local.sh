#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in node python3 curl; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. Stop here and check your installation."; exit 1; }
done
node -e 'if(Number(process.versions.node.split(".")[0]) < 22) process.exit(1)' || { echo "Please use Node.js 22 or later for this lab."; exit 1; }
node --test release/test.js
work=$(mktemp -d)
trap 'if [[ -n "${pid:-}" ]]; then kill "$pid" 2>/dev/null || true; fi; rm -rf "$work"' EXIT
cp -R release "$work/"
cd "$work"
bash release/package.sh 1234567890123456789012345678901234567890
python3 -m http.server 18927 --bind 127.0.0.1 --directory bundle/site >server.log 2>&1 &
pid=$!
sleep 1
kill -0 "$pid"
bash bundle/hooks/verify.sh --local
touch bundle/site/drill.fail
if result=$(bash bundle/hooks/verify.sh --local 2>&1); then echo 'Failure missed'; exit 1; fi
[[ "$result" == "Deliberate lab failure" ]] || { echo "Unexpected error $result"; exit 1; }
echo "Expected failure detected"
rm bundle/site/drill.fail
bash bundle/hooks/verify.sh --local
echo "PASS - Local checks complete. AWS rollback has not been tested."
