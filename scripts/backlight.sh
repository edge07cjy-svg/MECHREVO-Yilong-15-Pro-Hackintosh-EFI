#!/bin/bash
# Written by the NVIDIA driver install (patched for default GUID NVRAM key & fast boot restore).
PATH=/usr/bin:/bin:/usr/sbin:/sbin
V=7C436110-AB2A-4BBB-A880-FE41995C9F82; F=/Library/NullMoth/backlight.level; LOG=/Library/NullMoth/backlight.log
OID=debug.nvrmfb_backlight_restore
# The variable as six hex digits: version 2 and the little-endian 16-bit level. Empty when absent or another version.
cur() {
  local xml v
  xml=$(nvram -x -p 2>/dev/null) || return 0
  v=$(printf '%s' "$xml" | plutil -extract "nullmoth-backlight" raw -o - - 2>/dev/null || printf '%s' "$xml" | plutil -extract "$V:nullmoth-backlight" raw -o - - 2>/dev/null)
  v=$(printf '%s' "$v" | base64 -D 2>/dev/null | od -An -tx1 | tr -d ' \n')
  case $v in 02[0-9a-f][0-9a-f][0-9a-f][0-9a-f]) echo "$v";; esac
}
note() {
  echo "$(date) $*" >> "$LOG"
  # bounded: the last 200 lines
  [ "$(wc -l < "$LOG")" -le 200 ] || { tail -n 200 "$LOG" > "$LOG.tmp" && mv -f "$LOG.tmp" "$LOG"; }
}
saved=$(cat "$F" 2>/dev/null)
case $saved in 02[0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;; *) saved=;; esac
# The entry point exists once the internal panel's brightness control is up; no panel within two minutes: nothing to do.
n=0
until sysctl -n $OID >/dev/null 2>&1; do
  n=$((n + 1)); [ "$n" -le 600 ] || exit 0
  sleep 0.2
done
now=$(cur)
if [ -n "$saved" ] && [ "$now" != "$saved" ]; then
  lvl=$(( 0x${saved:2:2} + 0x${saved:4:2} * 256 ))
  if sysctl -w $OID=$lvl >/dev/null 2>&1; then
    note "NVRAM held ${now:-nothing}, the saved copy $saved: level $lvl restored"
  else
    note "NVRAM held ${now:-nothing}, the saved copy $saved: the driver refused the restore (brightness already moved)"
  fi
fi
last=$saved
save() {
  v=$(cur)
  [ -n "$v" ] && [ "$v" != "$last" ] || return 0
  printf '%s\n' "$v" > "$F.tmp" && mv -f "$F.tmp" "$F" && last=$v
}
save
# Copy the variable every 10 s and once more at shutdown (launchd sends TERM).
trap 'save; exit 0' TERM INT
while :; do
  sleep 10 & wait $!
  save
done
