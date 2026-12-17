# Watches the kernel log for unrecoverable NVIDIA GPU faults (Xid 79 "fallen off
# the bus", Xid 154 "Reboot/Reset Required") and reboots the machine, since the
# driver can't recover from these without one. Guarded against boot loops: after
# MAX_REBOOTS fault-reboots inside WINDOW_SEC it logs and leaves the machine up.
#
# Env: MAX_REBOOTS, WINDOW_SEC, GRACE_SEC, FORCE_AFTER_SEC, STATE_DIRECTORY,
#      JOURNAL_CMD (test hook), DRY_RUN=1 (test hook: print actions only)

state="${STATE_DIRECTORY:-/var/lib/gpu-fault-watchdog}"
events="$state/events"
touch "$events"

act() {
  if [ "${DRY_RUN:-0}" = 1 ]; then echo "DRY_RUN: $*"; else "$@"; fi
}

# -b 0 without -n 0: also catch a fault that happened earlier this boot,
# before this service started (e.g. the GPU is dead right from boot).
${JOURNAL_CMD:-journalctl -k -b 0 -f -o cat} | while IFS= read -r line; do
  case "$line" in
    *"GPU has fallen off the bus"* | *"Node Reboot Required"* | *"GPU Reset Required"* | *"Drain and Reset Required"*) ;;
    *) continue ;;
  esac

  echo "GPU fault detected: $line"
  now=$(date +%s)
  recent=$(awk -v cutoff=$((now - WINDOW_SEC)) '$1 >= cutoff' "$events" | wc -l)

  if [ "$recent" -ge "$MAX_REBOOTS" ]; then
    echo "Already rebooted $recent time(s) for GPU faults in the last ${WINDOW_SEC}s; NOT rebooting (boot-loop guard). Machine stays up without that GPU."
    continue
  fi

  echo "$now $line" >>"$events"
  sync
  echo "Rebooting in ${GRACE_SEC}s (fault-reboot $((recent + 1))/$MAX_REBOOTS in window)."

  # Fallback if a clean shutdown hangs on the wedged driver (e.g. a stuck Xorg).
  # DefaultDependencies=no keeps this unit alive through the shutdown transaction.
  act systemd-run --unit=gpu-fault-force-reboot --collect -p DefaultDependencies=no \
    bash -c "sleep $FORCE_AFTER_SEC; echo s > /proc/sysrq-trigger; sleep 5; echo u > /proc/sysrq-trigger; sleep 2; echo b > /proc/sysrq-trigger"

  act sleep "$GRACE_SEC"
  act systemctl reboot
  exit 0
done
