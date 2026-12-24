#!/usr/bin/env bash
# Builds the site that GitHub Pages serves.
# Before launch: only the countdown page. From launch on: the countdown page plus the decrypted levels.
# Local test: NOW=<unix seconds> RELEASE_KEY="$(cat .release-key)" scripts/build.sh /tmp/site
set -euo pipefail
cd "$(dirname "$0")/.."
START=1798153200   # 2026-12-24T23:00:00Z = 25.12.2026 00:00 Hamburg
OUT="${1:-_site}"
NOW="${NOW:-$(date -u +%s)}"
rm -rf "$OUT"; mkdir -p "$OUT"
cp index.html "$OUT/"
if [ "$NOW" -ge "$START" ]; then
  : "${RELEASE_KEY:?RELEASE_KEY is not set}"
  export KEY="$(printf %s "$RELEASE_KEY" | tr -d '[:space:]')"   # ignore stray newlines from pasting
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:KEY -in sealed/levels.tar.gz.enc | tar -xzf - -C "$OUT"
  echo "LIVE build: $(ls "$OUT" | tr '\n' ' ')"
else
  echo "Countdown build: $(( (START - NOW) / 3600 )) hours to launch"
fi
