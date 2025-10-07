#!/bin/bash
set -e

GROUP="hw2"
MEM_LIMIT="60M"
CPU_LIMIT_PERCENT=20
PERIOD_US=100000
PYTHON_SCRIPT="$HOME/cgroups-hw/memory_eater.py"

sudo cgcreate -g memory,cpu:/$GROUP
sudo cgset -r memory.limit_in_bytes=$MEM_LIMIT $GROUP
sudo cgset -r memory.swappiness=0 $GROUP || true
sudo cgset -r cpu.cfs_period_us=$PERIOD_US $GROUP
sudo cgset -r cpu.cfs_quota_us=$((PERIOD_US * CPU_LIMIT_PERCENT / 100)) $GROUP

sudo cgget -g memory,cpu:/$GROUP | grep -E "limit|quota"

( watch -n 0.5 "sudo cgget -r memory.usage_in_bytes $GROUP" ) &
WATCH_PID=$!

set +e
sudo cgexec -g memory,cpu:/$GROUP python3 "$PYTHON_SCRIPT"
set -e

kill $WATCH_PID 2>/dev/null || true

sudo dmesg | tail -n 50 | grep -E "Out of memory|Killed process" || true

sudo cgdelete -g memory,cpu:/$GROUP || true
