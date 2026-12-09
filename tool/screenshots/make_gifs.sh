#!/usr/bin/env bash
# Turns the frames from capture_test.dart into looping GIFs.
set -euo pipefail
sudo apt-get install -y imagemagick >/dev/null
cd "$(dirname "$0")/../../doc/frames"
for prefix in $(ls | sed -E 's/_[0-9]+\.png$//' | sort -u); do
  files=$(ls ${prefix}_*.png)
  last=$(echo "$files" | tail -n 1)
  if [ "$prefix" = "en" ] || [ "$prefix" = "fa" ]; then
    out="typing_${prefix}"
  else
    out="$prefix"
  fi
  convert -delay 70 $files $last $last $last \
    -resize 560x -colors 128 -loop 0 -layers Optimize \
    "../screenshots/${out}.gif"
done
cd ..
rm -rf frames
ls -la screenshots
