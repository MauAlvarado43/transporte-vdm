#!/usr/bin/env sh
# Usage: bin/setup.sh. Fetches dependencies and checks the environment.
set -e
cd "$(dirname "$0")/.."
. bin/scripts/env.sh
flutter --version
flutter pub get
command -v node >/dev/null 2>&1 || echo "Note: without Node.js you cannot regenerate the data (bin/data.sh)."
echo "Done."
