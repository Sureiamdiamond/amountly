#!/usr/bin/env bash
# Turns the frames of gifs_test.dart into looping GIFs in doc/screenshots.
# A frame is called <name>-<number>-<hundredths of a second>.png.
# Needs ImageMagick and gifsicle.
set -euo pipefail
cd "$(dirname "$0")/../../doc/frames"
for name in $(ls | sed 's/-.*//' | sort -u); do
  frames=()
  for file in "$name"-*.png; do
    hundredths=${file##*-}
    frames+=(-delay "${hundredths%.png}" "$file")
  done
  convert "${frames[@]}" +dither -colors 128 -loop 0 -layers Optimize gif:- |
    gifsicle -O3 --no-warnings -o "../screenshots/$name.gif"
done
cd ..
rm -rf frames
