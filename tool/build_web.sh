#!/usr/bin/env bash
# Builds the web bundle with a real build number, a cache-busted entry file and
# no service worker, then zips it for upload.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="/downloads/sdk/flutter/bin:$PATH"

BUILD_NUMBER="${BUILD_NUMBER:-$(date +%Y%m%d%H%M)}"
sed -i "s/^version: .*/version: 1.0.0+${BUILD_NUMBER}/" pubspec.yaml

flutter build web --release --pwa-strategy=none

HASH=$(sha256sum build/web/main.dart.js | cut -c1-12)
python3 - "$HASH" <<'PY'
import re, sys
hash_ = sys.argv[1]
path = 'build/web/flutter_bootstrap.js'
src = open(path).read()
out = re.sub(r'main\.dart\.js(?!\?)', 'main.dart.js?v=%s' % hash_, src)
open(path, 'w').write(out)
print('entry ->', re.findall(r'main\.dart\.js\?v=[0-9a-f]+', out)[:1])
PY

rm -f build/web/flutter_service_worker.js
python3 -c "import json;print('version.json ->', json.load(open('build/web/version.json')))"

ZIP="/downloads/tabletrack_pos_web_${BUILD_NUMBER}.zip"
rm -f "$ZIP"
(cd build/web && zip -qr "$ZIP" .)
echo "zip -> $ZIP ($(du -h "$ZIP" | cut -f1))"
