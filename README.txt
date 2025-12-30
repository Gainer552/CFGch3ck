Config Ch3ck

Overview

Config Ch3ck is a Linux security analysis tool that treats system configuration as executable logic.

Instead of looking for traditional vulnerabilities or malware, Config Ch3ck focuses on configuration-defined authority — the often-overlooked reality that combinations of “harmless” settings can together create powerful, unintended privilege.

The tool creates immutable configuration baselines and compares them over time to detect:

- Privilege amplification.
- Policy drift.
- Persistence mechanisms.
- Latent execution paths.
- Configuration-based backdoors.
- Compositional authority changes.

Config Ch3ck is designed to surface what the system allows, not just what is currently running.

Core Idea

Most security tooling assumes:
- Configuration is static.
- Risk comes from bugs or exploits.

Config Ch3ck assumes:
- Configuration is a program.
- Authority emerges from composition.
- Security failures can exist without exploits.

This is combinatorial authority, not vulnerability scanning.

What cfgch3ck Collects

cfgch3ck captures configuration and policy data across the Linux control plane, including:

- Kernel boot parameters.
- Full sysctl state.
- Scheduler tunables.
- NUMA policies.
- IRQ affinities.
- cgroups and resource controls.
- Users and groups.
- PAM configuration.
- sudoers and drop-ins.
- Linux capabilities.
- Filesystem mounts, ACLs, and xattrs.
- systemd units and service policies.
- D-Bus configuration.
- binfmt_misc.
- Namespace exposure.
- Network sysctls.
- iptables and nftables rules.
- udev rules.
- modprobe configuration.
- sysctl drop-in ordering.
- Debug and introspection interfaces.

The output represents a semantic snapshot of system authority.

How It Works

cfgch3ck provides two modes of operation:

1. Create immutable baseline. 
   - Captures all relevant configuration.
   - Writes a timestamped .txt baseline.
   - Marks the file immutable using chattr +i.

2. Compare two baselines  
   - Diffs two baseline files.
   - Displays anomalies in a color-coded table.
   - Highlights ADDED and REMOVED configuration lines.
   - Logs anomalies to an immutable report file.

Only changes are shown. There is no value judgment hardcoded into the tool — interpretation is left to the user.

Requirements

- Linux system.
- Bash
- diff
- column
- grep
- chattr (e2fsprogs)

Root privileges are required.

cfgch3ck must be run with sudo in order to:
- Access protected kernel and system configuration.
- Read security-relevant files.
- Set immutable attributes on output files.

Usage

Make the script executable: chmod +x cfgch3ck.sh

Run with sudo: sudo ./cfgch3ck.sh

You will be prompted to select:

    1) Create immutable configuration baseline.
    2) Compare two baselines for anomalies.

Follow the prompts to supply baseline paths when comparing.

Output

- Baseline files are written to the current working directory.
- Filenames include UTC timestamps.
- Comparison reports are also written to the current directory.
- Baseline and report files are marked immutable (chattr +i) to preserve integrity.

Threat Model

Config Ch3ck is intended to detect:

- Post-compromise persistence via configuration.
- Stealth privilege escalation.
- Misconfiguration-based authority drift.
- Insider abuse of legitimate configuration channels.
- Policy changes that create unintended execution or control.

It is not a malware scanner, IDS, EDR, or live forensics tool.

Design Philosophy

- No agents.
- No background monitoring.
- No signatures.
- No assumptions about “good” or “bad” values.
- Trust the user, not automation.

Config Ch3ck provides visibility, not decisions.

Legal Disclaimer

This software is provided “as is”, without warranty of any kind, express or implied.

The author(s) and contributors make no guarantees regarding:
- Accuracy
- Completeness
- Fitness for a particular purpose.
- Security outcomes.

Config Ch3ck is intended for defensive security, research, auditing, and educational use only.

You are solely responsible for:
- How you use this tool.
- Ensuring you have authorization to analyze the target system.
- Complying with all applicable laws, policies, and regulations.

The author(s) shall not be held liable for any damages, losses, or legal consequences arising from the use or misuse of this software.

By using Config Ch3ck, you acknowledge and accept these terms.