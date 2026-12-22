#!/usr/bin/env bash
# Prints the CHANGELOG.md section of a version, ready for a GitHub release:
#   tool/release_notes.sh 1.6.0
#
# GitHub keeps every line break of release notes, so wrapped lines are joined.
set -euo pipefail
awk -v version="$1" '
  function flush() { if (text != "") print text; text = "" }
  /^## / { flush(); on = ($2 == version); next }
  !on { next }
  /^ *```/ { flush(); print; code = !code; next }
  code { print; next }
  /^ *$/ { flush(); print ""; next }
  /^ *[-*] / { flush(); text = $0; next }
  text != "" { sub(/^ +/, ""); text = text " " $0; next }
  { text = $0 }
  END { flush() }
' "$(dirname "$0")/../CHANGELOG.md" | cat -s | sed -e '/./,$!d'
