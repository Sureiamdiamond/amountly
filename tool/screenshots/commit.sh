#!/usr/bin/env bash
set -euo pipefail
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add doc
git commit -m "Update screenshots and GIFs" || { echo "nothing to commit"; exit 0; }
git pull --rebase --autostash
git push
