#!/usr/bin/env bash
# ================================================================
#  Pi-hole ad/spyware/tracker stack installer (run ON the Pi)
#  Usage:  chmod +x setup.sh && sudo ./setup.sh
#  Safe to re-run; it skips entries that already exist.
# ================================================================
set -euo pipefail

echo ">> Adding blocklist subscriptions..."
grep '^https' adlists.txt | while read -r url; do
  echo "   + $url"
  pihole -a adlist add "$url" 2>/dev/null || \
    sqlite3 /etc/pihole/gravity.db \
    "INSERT OR IGNORE INTO adlist (address,enabled) VALUES ('$url',1);"
done

echo ">> Adding tracker regex filters..."
grep -E '^\^' regex-deny.txt | while read -r rx; do
  echo "   + $rx"
  pihole --regex "$rx" 2>/dev/null || true
done

echo ">> Adding allowlist entries..."
grep -vE '^#|^$' allowlist.txt | while read -r dom; do
  echo "   + allow $dom"
  pihole allow "$dom" 2>/dev/null || true
done

echo ">> Rebuilding gravity (downloading all lists)..."
pihole -g

echo ">> Done. Review blocked domains over the next few days and"
echo "   allowlist anything legit that breaks:  pihole allow <domain>"
