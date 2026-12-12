#!/usr/bin/env bash
set -uo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin

asn="${1:-}"
asn=$(printf '%s' "$asn" | tr -cd '0-9')
[ -n "$asn" ] || exit 0

timeout 6s curl -4 -fsS --max-time 5 --max-filesize 524288 \
  "https://api.bgpview.io/asn/${asn}/prefixes" 2>/dev/null |
  jq -r '[.data.ipv4_prefixes[]?.prefix | strings |
    select(test("^[0-9]{1,3}(\\.[0-9]{1,3}){3}/[0-9]{1,2}$"))][:12] | join(", ")'
