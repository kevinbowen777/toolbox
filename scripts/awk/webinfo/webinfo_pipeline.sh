#!/usr/bin/env bash

# ------------------------------------------------------------------------ #
# author: Kevin Bowen <kevin.bowen@gmail.com>
# name: webinfo_run.sh
# description:
#     Run webinfo.awk script and format output with csview
#
# source : http://www.github.com/kevinbowen777/toolbox.git
# Last modified: 20260610
# dependencies:
#   webinfo.awk
#   csview
#
# ------------------------------------------------------------------------ #

set -euo pipefail

spinner() {
  local pid=$1
  local delay=0.1
  # shellcheck disable=SC1003
  local spokes=('|' '/' '-' '\')

  # Check returns 0 if the process is running, 1 if it has exited.
  # The spinner loop continues as long as the background job is alive.
  while kill -0 "$pid" 2>/dev/null; do
    for spoke in "${spokes[@]}"; do
      printf "\r  [%s] Working..." "$spoke"
      sleep "$delay"
    done
  done
  printf "\r  [+] Done.          \n"
}

echo "Fetching website status and site details..."

awk -f webinfo.awk websites.csv > webinfo.csv &
spinner $!
# Captures the background job's exit code so errors propogate correctly.
wait $!

sleep 1
echo "Formatting results..."
sleep 3
csview -n -s rounded webinfo.csv
