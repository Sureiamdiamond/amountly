#!/usr/bin/env bash
# Turns the typing frames from capture_test.dart into looping GIFs.
set -euo pipefail
sudo apt-get install -y imagemagick >/dev/null
cd "$(dirname "$0")/../../doc/frames"
for lang in en fa; do
  files=$(ls ${lang}_*.png)
  last=$(echo "$files" | tail -n 1)
  convert -delay 40 $files $last $last $last $last $last \
    -resize 560x -colors 128 -loop 0 -layers Optimize \
    "../screenshots/typing_${lang}.gif"
done
cd ..
rm -rf frames
ls -la screenshots
