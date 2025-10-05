#!/usr/bin/env bash
# server-stats.sh — Basic server performance snapshot
# Usage: bash server-stats.sh

set -euo pipefail

hr() { printf '%*s\n' "$(tput cols 2>/dev/null || echo 80)" '' | tr ' ' -; }

section() { hr; echo "$1"; hr; }

# -------- CPU Usage (total) via /proc/stat (portable) --------
cpu_usage() {
  # Read two samples 1 second apart and compute active/total deltas
  read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
  t1_total=$((user+nice+system+idle+iowait+irq+softirq+steal))
  t1_idle=$((idle+iowait))
  sleep 1
  read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
  t2_total=$((user+nice+system+idle+iowait+irq+softirq+steal))
  t2_idle=$((idle+iowait))
  total_diff=$((t2_total - t1_total))
  idle_diff=$((t2_idle - t1_idle))
  cpu_pct=$(awk -v t=$total_diff -v i=$idle_diff 'BEGIN{ if(t==0){print 0}else{printf "%.1f", (100*(t-i)/t)} }')
  echo "$cpu_pct"
}

# -------- Memory Usage --------
memory_usage() {
  # Use 'free' when available, else parse /proc/meminfo
  if command -v free >/dev/null 2>&1; then
    # Prefer MemAvailable if provided by free -m (modern procps)
    read _ total used free shared buff_cache available < <(free -m | awk '/^Mem:/ {print $2, $3, $4, $5, $6, $7}')
    # When 'available' is present use it for "free-ish" memory
    if [[ -n "${available:-}" && "$available" -gt 0 ]]; then
      used_eff=$((total - available))
      pct=$(awk -v u=$used_eff -v t=$total 'BEGIN{printf "%.1f", (100*u/t)}')
      echo "Total: ${total}MiB | Used (≈): ${used_eff}MiB | Free (≈): ${available}MiB | Usage: ${pct}%"
    else
      pct=$(awk -v u=$used -v t=$total 'BEGIN{printf "%.1f", (100*u/t)}')
      echo "Total: ${total}MiB | Used: ${used}MiB | Free: ${free}MiB | Usage: ${pct}%"
    fi
  else
    # Fallback: /proc/meminfo (kB)
    eval "$(awk -F': *' '/MemTotal|MemFree|Buffers|Cached|SReclaimable|Shmem/ {gsub(" kB","",$2); gsub(" ","",$1); print $1"="$2} ' /proc/meminfo)"
    total=$MemTotal
    # Approx available: MemFree + Buffers + Cached + SReclaimable - Shmem
    available=$((MemFree + Buffers + Cached + SReclaimable - Shmem))
    used=$((total - available))
    pct=$(awk -v u=$used -v t=$total 'BEGIN{printf "%.1f", (100*u/t)}')
    echo "Total: $((total/1024))MiB | Used (≈): $((used/1024))MiB | Free (≈): $((available/1024))MiB | Usage: ${pct}%"
  fi
}

# -------- Disk Usage (all filesystems + total) --------
disk_usage() {
  if df -h --output=source,size,used,avail,pcent 2>/dev/null | grep -q .; then
    echo "Per-filesystem:"
    df -h --output=source,size,used,avail,pcent | sed '1s/^/DEVICE              SIZE  USED  AVAIL  USE%/;2,$s/^/ /'
  else
    echo "Per-filesystem:"
    df -h | sed '1,1!b; s/Use%/USE%/'
    df -h
  fi

  # Total across mounted filesystems (ignoring tmpfs/overlay/etc.)
  # Filter common virtual FS types; adjust as needed
  echo
  echo "Total (physical/local filesystems):"
  df -kPT | awk '
    BEGIN{total=0; used=0}
    NR>1 && $2 !~ /^(tmpfs|overlay|devtmpfs|squashfs|proc|sysfs|cgroup|pstore|securityfs|debugfs|tracefs|ramfs|autofs|fusectl|mqueue|bpf|hugetlbfs)$/ {
      total += $3 + $4; used += $3
    }
    END{
      if (total==0){print "N/A"} else {
        pct=100*used/total
        printf "Total: %.1fGiB | Used: %.1fGiB | Free: %.1fGiB | Usage: %.1f%%\n", total/1048576, used/1048576, (total-used)/1048576, pct
      }
    }'
}

# -------- Top Processes --------
top_procs_cpu() {
  # Top 5 by %CPU (aggregate across threads as reported by ps)
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | awk 'NR==1{printf "%-8s %-25s %6s %6s\n",$1,$2,$3,$4} NR>1{printf "%-8s %-25s %6s %6s\n",$1,$2,$3,$4}' | head -n 6
}

top_procs_mem() {
  ps -eo pid,comm,%mem,%cpu --sort=-%mem | awk 'NR==1{printf "%-8s %-25s %6s %6s\n",$1,$2,$3,$4} NR>1{printf "%-8s %-25s %6s %6s\n",$1,$2,$3,$4}' | head -n 6
}

# -------- Stretch: OS, uptime, load, users, failed logins --------
os_version() {
  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    echo "${PRETTY_NAME:-$NAME $VERSION}"
  elif command -v lsb_release >/dev/null 2>&1; then
    lsb_release -d | cut -f2-
  else
    uname -a
  fi
}

uptime_human() {
  if uptime -p >/dev/null 2>&1; then uptime -p; else uptime; fi
}

load_average() {
  awk '{printf "%s (1m)  %s (5m)  %s (15m)\n",$1,$2,$3}' /proc/loadavg
}

logged_in_users() {
  if who | grep -q .; then
    who
  else
    echo "No users currently logged in."
  fi
}

failed_logins() {
  # Try lastb (requires root & btmp), else parse auth logs if present
  if command -v lastb >/dev/null 2>&1 && [[ -r /var/log/btmp ]]; then
    echo "(showing most recent 10)"
    lastb -F | head -n 10
  elif [[ -r /var/log/auth.log ]]; then
    echo "(auth.log recent failures)"
    grep -E "Failed password|authentication failure" /var/log/auth.log | tail -n 10
  elif journalctl --no-pager -u ssh 1>/dev/null 2>&1; then
    echo "(journalctl ssh recent failures)"
    journalctl --no-pager -u ssh -n 200 2>/dev/null | grep -E "Failed password|authentication failure" | tail -n 10 || true
  else
    echo "Failed-login data not available (needs root or system logs)."
  fi
}

# ================== OUTPUT ==================
section "SYSTEM"
printf "OS: %s\n" "$(os_version)"
printf "Uptime: %s\n" "$(uptime_human)"
printf "Load Average: %s\n" "$(load_average)"

section "CPU"
printf "Total CPU Usage: %s%%\n" "$(cpu_usage)"

section "MEMORY"
memory_usage

section "DISK"
disk_usage

section "TOP 5 PROCESSES BY CPU"
top_procs_cpu

section "TOP 5 PROCESSES BY MEMORY"
top_procs_mem

section "LOGGED-IN USERS"
logged_in_users

section "FAILED LOGIN ATTEMPTS"
failed_logins

hr
echo "Done."
