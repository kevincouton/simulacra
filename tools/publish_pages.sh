#!/usr/bin/env bash
# Build the research site and publish the GitHub Pages mirror under docs/.
# Run from anywhere: tools/publish_pages.sh
set -euo pipefail
cd "$(dirname "$0")/.."

cargo run -q -p simulacra-tracker

rm -rf docs/research
mkdir -p docs
cp -r site/dist docs/research

# The tracker emits absolute https://simulation.lucanian.app links; make them
# relative so the mirror works under /<repo>/research/. The playground (/app/)
# is not mirrored — keep it absolute.
find docs/research -type f \( -name '*.html' -o -name '*.txt' -o -name '*.xml' \) -exec sed -i \
  -e 's|https://simulation.lucanian.app/app/|@@PLAYGROUND@@|g' \
  -e 's|https://simulation.lucanian.app||g' \
  -e 's|@@PLAYGROUND@@|https://simulation.lucanian.app/app/|g' \
  -e 's|href="/"|href="./"|g' \
  -e 's|href=""|href="./"|g' \
  {} +

touch docs/.nojekyll
echo "published: docs/index.html + docs/research/ ($(ls docs/research | wc -l) files)"
