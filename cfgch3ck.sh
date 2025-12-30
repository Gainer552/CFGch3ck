#!/usr/bin/env bash

set -euo pipefail

RED="\e[31m"
RESET="\e[0m"

TIMESTAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
CWD="$(pwd)"

require_root() {
    if [[ $EUID -ne 0 ]]; then
        echo "Must be run as root."
        exit 1
    fi
}

capture_section() {
    local title="$1"
    shift
    echo "===== ${title} ====="
    "$@" 2>/dev/null || echo "[ERROR COLLECTING ${title}]"
    echo
}

create_baseline() {
    require_root

    OUTFILE="${CWD}/system_baseline_${TIMESTAMP}.txt"

    {
        echo "CONFIGURATION AS EXECUTABLE LOGIC BASELINE"
        echo "Timestamp: ${TIMESTAMP}"
        echo "Hostname: $(hostname)"
        echo "Kernel: $(uname -a)"
        echo

        capture_section "KERNEL BOOT PARAMETERS" cat /proc/cmdline
        capture_section "SYSCTL VALUES" sysctl -a
        capture_section "CGROUPS" mount | grep cgroup
        capture_section "CGROUP TREE" find /sys/fs/cgroup -maxdepth 3 -type f -print
        capture_section "NUMA POLICIES" numactl --hardware
        capture_section "IRQ AFFINITIES" grep . /proc/irq/*/smp_affinity
        capture_section "SCHEDULER TUNABLES" sysctl kernel.sched*
        capture_section "USERS" getent passwd
        capture_section "GROUPS" getent group
        capture_section "PAM CONFIGURATION" grep -R . /etc/pam.d
        capture_section "SUDOERS" grep -R . /etc/sudoers /etc/sudoers.d
        capture_section "CAPABILITIES" getcap -r /
        capture_section "MOUNT OPTIONS" mount
        capture_section "ACLs" getfacl -R /etc
        capture_section "SYSTEMD UNITS" systemctl list-unit-files
        capture_section "SYSTEMD SERVICE POLICIES" systemctl show --all
        capture_section "BINFMTS" cat /proc/sys/fs/binfmt_misc/status
        capture_section "NAMESPACES" lsns
        capture_section "NETWORK SYSCTLS" sysctl net
        capture_section "FIREWALL RULES" iptables -S
        capture_section "NFTABLES" nft list ruleset
        capture_section "DBUS POLICIES" grep -R . /etc/dbus-1
        capture_section "PROC PERMISSIONS" mount | grep proc
        capture_section "DEBUG INTERFACES" ls /sys/kernel/debug
        capture_section "UDEV RULES" grep -R . /etc/udev
        capture_section "MODPROBE CONFIG" grep -R . /etc/modprobe.d
        capture_section "SYSCTL DROP-INS" grep -R . /etc/sysctl.d

    } > "$OUTFILE"

    chattr +i "$OUTFILE"

    echo "Baseline created and made immutable:"
    echo "$OUTFILE"
}

compare_baselines() {
    require_root

    read -rp "Enter full path to FIRST baseline: " BASE1
    read -rp "Enter full path to SECOND baseline: " BASE2

    if [[ ! -f "$BASE1" || ! -f "$BASE2" ]]; then
        echo "Both files must exist."
        exit 1
    fi

    REPORT="${CWD}/config_anomaly_report_${TIMESTAMP}.txt"

    {
        echo "CONFIGURATION ANOMALY REPORT"
        echo "Generated: ${TIMESTAMP}"
        echo "Baseline A: $BASE1"
        echo "Baseline B: $BASE2"
        echo
        diff -u "$BASE1" "$BASE2" || true
    } > "$REPORT"

    echo -e "${RED}"
    diff -u "$BASE1" "$BASE2" | \
        grep -E '^\+|^\-' | \
        grep -v '^\+\+\+|^\-\-\-' | \
        awk '
        BEGIN {
            printf "%-8s | %-80s\n", "CHANGE", "CONFIGURATION LINE"
            print "------------------------------------------------------------------------------------------"
        }
        {
            if ($0 ~ /^\+/) printf "%-8s | %-80s\n", "ADDED", substr($0,2)
            if ($0 ~ /^\-/) printf "%-8s | %-80s\n", "REMOVED", substr($0,2)
        }' | column -t -s '|'

    echo -e "${RESET}"

    chattr +i "$REPORT"

    echo
    echo "Anomaly report created and made immutable:"
    echo "$REPORT"
}

menu() {
    echo
    echo "Configuration Authority Analyzer"
    echo "--------------------------------"
    echo "1) Create immutable configuration baseline"
    echo "2) Compare two baselines for anomalies"
    echo
    read -rp "Select option [1-2]: " CHOICE

    case "$CHOICE" in
        1) create_baseline ;;
        2) compare_baselines ;;
        *) echo "Invalid option." ;;
    esac
}

menu