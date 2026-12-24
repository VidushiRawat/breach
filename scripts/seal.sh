#!/usr/bin/env bash
# Encrypts everything in levels/ into sealed/levels.tar.gz.enc.
# levels/ is gitignored; only the encrypted file is committed, so nothing is readable before launch.
# Run this after every change to a level page, then commit and push.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .release-key ] || { openssl rand -base64 48 > .release-key; echo "Created a new .release-key. Copy it into the GitHub secret RELEASE_KEY."; }
COPYFILE_DISABLE=1 tar -czf - -C levels --exclude .DS_Store . \
  | openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -pass file:.release-key -out sealed/levels.tar.gz.enc
echo "Sealed: $(ls levels | tr '\n' ' ')"
