#!/usr/bin/env bash
# Renders the tmux status-right as a flat, nord-tinted readout:
#   CPU 7%  |  RAM 20%  |  LOAD 0.78
#
# Pure ASCII output (separators are plain "|"), so nothing can be stripped by
# editors the way powerline glyphs are.
#
# CPU% is computed from a /proc/stat delta cached between refreshes, so the call
# returns instantly (no blocking sample) and stays accurate. LOAD is the
# 1-minute load average from /proc/loadavg.

set -uo pipefail

# Nord palette — orange "umbrella" accent
NORD3='#4c566a'   # dim separators
NORD8='#88c0d0'   # orange accent (load value)
NORD9='#81a1c1'   # orange accent (labels)
NORD13='#ebcb8b'  # yellow  (warn)
NORD14='#a3be8c'  # green   (ok)
NORD11='#bf616a'  # red     (high)

STATE="${TMPDIR:-/tmp}/tmux-status-cpu.$(id -u)"

# ---- CPU % from /proc/stat delta ----------------------------------------
read -r _ u n s i w irq sirq steal _ < /proc/stat
idle=$((i + w))
total=$((u + n + s + i + w + irq + sirq + steal))

prev_total=0; prev_idle=0
[[ -r "$STATE" ]] && read -r prev_total prev_idle < "$STATE" 2>/dev/null
echo "$total $idle" > "$STATE"

dt=$((total - prev_total))
di=$((idle - prev_idle))
if (( dt > 0 )); then cpu=$(( (100 * (dt - di) + dt / 2) / dt )); else cpu=0; fi
(( cpu < 0 )) && cpu=0
(( cpu > 100 )) && cpu=100

# ---- RAM % from /proc/meminfo -------------------------------------------
mem_total=0; mem_avail=0
while read -r key val _; do
  case "$key" in
    MemTotal:)     mem_total=$val ;;
    MemAvailable:) mem_avail=$val ;;
  esac
  [[ $mem_total -gt 0 && $mem_avail -gt 0 ]] && break
done < /proc/meminfo
if (( mem_total > 0 )); then ram=$(( (100 * (mem_total - mem_avail) + mem_total / 2) / mem_total )); else ram=0; fi

# ---- load (1-min) -------------------------------------------------------
read -r load1 _ < /proc/loadavg

# ---- threshold value colors ---------------------------------------------
cpu_col=$NORD14; (( cpu >= 60 )) && cpu_col=$NORD13; (( cpu >= 85 )) && cpu_col=$NORD11
ram_col=$NORD14; (( ram >= 60 )) && ram_col=$NORD13; (( ram >= 85 )) && ram_col=$NORD11

# ---- render (flat, "|" separators, blends with nord's black bar) ---------
# Labels in frost blue; values carry the threshold color (green/yellow/red).
sep="#[fg=${NORD3},bg=black,nobold]  |  "
printf '#[fg=%s,bg=black,nobold] CPU #[fg=%s,bold]%s%%'  "$NORD9" "$cpu_col" "$cpu"
printf '%s#[fg=%s,nobold]RAM #[fg=%s,bold]%s%%'          "$sep"   "$NORD9" "$ram_col" "$ram"
printf '%s#[fg=%s,nobold]LOAD #[fg=%s,bold]%s '          "$sep"   "$NORD9" "$NORD8"   "$load1"
