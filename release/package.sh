#!/bin/bash
set -euo pipefail
[[ "$1" =~ ^[0-9a-f]{40}$ ]]
mkdir bundle
cp -R release/{site,hooks,deployspec.yml} bundle/
printf '%s\n' "$1" > bundle/site/version.txt
sed "s/__VERSION__/$1/g" release/site/index.html > bundle/site/index.html
if [[ -f release/drill.fail ]]; then printf '%s\n' '#!/bin/bash' 'echo "Deliberate lab failure" >&2' 'exit 1' > bundle/hooks/verify.sh; fi
chmod 755 bundle/hooks/*.sh
