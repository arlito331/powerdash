#!/usr/bin/env bash
#
# One-time setup: put the 5 iOS/TestFlight signing secrets on the powerdash repo.
# Run this ON YOUR MAC (where your KEYS live). It handles the base64 of the .p8
# for you, so you never have to encode it by hand.
#
# Prereqs (one time):
#   brew install gh
#   gh auth login          # pick GitHub.com, HTTPS, log in via browser
#
# Then just run:
#   bash app/tools/setup-ios-secrets.sh
#
# Every value is the SAME one your fixwatch-app uses (same Apple account +
# same shared fixwatch-certs repo). They live in your Dropbox APPS/KEYS.

set -euo pipefail
REPO="arlito331/powerdash"

echo "Setting the 5 signing secrets on $REPO"
echo "(values are hidden as you type where it matters)"
echo

read -rsp "1/5  MATCH_PASSWORD  (the match passphrase — SAME as FixWatch): " V; echo
gh secret set MATCH_PASSWORD -R "$REPO" --body "$V"

read -rsp "2/5  CERTS_TOKEN  (GitHub token that can READ fixwatch-certs): " V; echo
gh secret set CERTS_TOKEN -R "$REPO" --body "$V"

read -rp  "3/5  ASC_KEY_ID  (short App Store Connect key id): " V
gh secret set ASC_KEY_ID -R "$REPO" --body "$V"

read -rp  "4/5  ASC_ISSUER_ID  (the long issuer UUID): " V
gh secret set ASC_ISSUER_ID -R "$REPO" --body "$V"

read -rp  "5/5  Path to your App Store Connect .p8 key file: " P8
P8="${P8/#\~/$HOME}"   # expand ~
if [ ! -f "$P8" ]; then echo "File not found: $P8"; exit 1; fi
base64 -i "$P8" | gh secret set ASC_KEY_CONTENT -R "$REPO"

echo
echo "All 5 secrets set. Now trigger the build:"
echo "  gh workflow run 'PowerDash TestFlight' -R $REPO"
echo "or open Actions → PowerDash TestFlight → Run workflow."
echo "~15-20 min later it lands in TestFlight."
