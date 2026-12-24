#!/usr/bin/env sh
# Usage: bin/data.sh [path to HTML]. Regenerates assets/data/ from the original HTML map.
set -e
cd "$(dirname "$0")/.."
HTML="${1:-$HOME/Downloads/Transporte-Valle-de-Mexico.html}"
if [ ! -f "$HTML" ]; then
    echo "$HTML not found. Pass the path: bin/data.sh /path/to/map.html"
    exit 1
fi
node tool/extract_data.mjs "$HTML" assets/data
