#!/usr/bin/env bash
# Test isolated copies. Replace timeout itself so no nmcli or pkexec runs.
set -euo pipefail
cd "$(dirname "$0")/.."
export sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
for file in scripts/{connection-for-interface,set-ip-mode}.sh; do
  sed '/^export PATH=/a timeout() { "$sandbox/mock" "$@"; }\nid() { echo 0; }' "$file" > "$sandbox/${file##*/}"
done
cd "$sandbox"
cat > mock <<'MOCK'
#!/usr/bin/env bash
set -eu
shift
echo "$*" >> calls
case "$*" in
  "nmcli -g GENERAL.CON-UUID device show eth2")
    case "$scenario" in
      inactive) exit 0 ;;
      changed) echo "$other" ;;
      switched) if grep -q "connection modify" calls; then echo "$other"; else echo "$uuid"; fi ;;
      *) echo "$uuid" ;;
    esac ;;
  "nmcli -g UUID connection show --active")
    echo "$uuid"
    if [[ $scenario == shared ]]; then echo "$uuid"; else echo "$other"; fi ;;
  "nmcli -g ipv4."*" connection show uuid $uuid")
    case $3 in
      ipv4.method) echo auto ;;
      ipv4.ignore-auto-dns) echo no ;;
      *) echo "" ;;
    esac ;;
  "nmcli connection modify uuid $uuid "*) ;;
  "nmcli connection up uuid $uuid ifname eth2")
    if [[ $scenario == rollback && $(grep -c 'connection up' calls) == 1 ]]; then exit 1; fi ;;
  *) echo "Unexpected $*" >> unexpected; exit 1 ;;
esac
MOCK
chmod +x mock connection-for-interface.sh
export uuid=11111111-1111-4111-a111-111111111111 other=22222222-2222-4222-a222-222222222222
export scenario
for scenario in dhcp manual inactive changed shared rollback switched; do
  : > calls
  mode=dhcp
  if [[ $scenario == manual ]]; then mode=manual; fi
  rc=0
  bash set-ip-mode.sh "$mode" eth2 192.0.2.5 24 192.0.2.1 "" "$uuid" 2>err || rc=$?
  [[ ! -e unexpected ]]
  writes=$(grep -c 'connection modify' calls || :)
  ups=$(grep -c 'connection up' calls || :)
  case "$scenario" in
    inactive|changed|shared) (( rc && writes == 0 && ups == 0 )) ;;
    rollback) (( rc && writes == 2 && ups == 2 )); grep -qx profile-apply-failed-restored err ;;
    switched) (( rc && writes == 2 && ups == 0 )); grep -qx profile-apply-failed-restored-not-activated err ;;
    *) (( rc == 0 && writes == 1 && ups == 1 )) ;;
  esac
  echo "PASS $scenario"
done
