# Incident Report — [Give it a name, e.g. "INC-001: SSH Brute Force Against Public-Facing VM"]

**Analyst:** [Your name]
**Date:** [Date]
**Severity:** [Low / Medium / High / Critical]
**Status:** [Resolved]

## 1. Summary
One or two sentences: what happened, in plain English.
> Example: "Between 14:02 and 14:11 UTC, a sustained SSH brute-force attack
> was detected against the victim VM (soc-project-victim, 20.xxx.xxx.xxx)
> from source IP 203.0.113.5. The Wazuh SIEM generated a level-10 alert
> after 6 failed logins within 2 minutes. No successful authentication occurred."

## 2. Timeline (all times UTC)
| Time | Event |
|------|-------|
| 14:02:03 | First failed SSH login attempt from 203.0.113.5 observed in auth.log |
| 14:02:15 | Wazuh custom rule 100010 triggers (6 failures / 2 min threshold) |
| 14:05:00 | Attack traffic stops |
| 14:06:00 | Analyst reviews Wazuh Threat Hunting dashboard, confirms no successful login (no rule 100011 fired) |

## 3. Detection
- **Detected by:** Wazuh custom rule ID 100010 (mapped to MITRE ATT&CK T1110 - Brute Force)
- **Data source:** sshd logs collected via Wazuh agent on victim VM
- **How discovered:** [proactive alert / manual log review / Defender for Cloud recommendation, etc]

## 4. Analysis
- **Source IP:** 203.0.113.5 — [note: this was YOUR own test IP in this lab;
  in a real incident you'd check whether it's known-malicious via threat intel]
- **Target:** victim VM, port 22 (SSH), user `azureuser`
- **Technique:** MITRE ATT&CK T1110 (Brute Force) — repeated password guessing
- **Outcome:** Attack was unsuccessful; no valid credentials were compromised.
- **Why it was possible:** NSG allowed inbound SSH from any address (see
  finding in Section 6).

## 5. Containment & Response Actions Taken
1. Confirmed no successful authentication occurred (checked for rule 100011 / auth.log "Accepted password" entries).
2. [If this were real: would isolate VM, rotate credentials, block source IP]
3. Restricted SSH NSG rule to only the analyst's IP (see Phase 8 hardening).

## 6. Root Cause
Network Security Group `soc-project-victim-nsg` allowed SSH (port 22) from
any source address instead of a restricted address range.

## 7. Remediation / Recommendations
- [x] Restrict SSH NSG rule to specific known IPs only
- [x] Enable key-based auth only (disable password auth in sshd_config)
- [ ] Consider Azure Bastion instead of exposing SSH directly to the internet
- [x] Alert threshold tuned to 6 attempts / 2 min — validated against false positives

## 8. Lessons Learned
[Your own reflection — e.g. "Open SSH to the internet is a very common
misconfiguration; this exercise reinforced why NSG rules should always be
scoped as narrowly as possible, and how quickly a properly tuned SIEM rule
catches this class of attack."]

---

## Second report to write: the Blob storage misconfiguration
Copy this same template and fill it out for Attack 4 (public Blob container)
using your Activity Log entry and any Defender for Cloud recommendation from
Phase 6. Two full incident reports (one network-layer, one cloud-config-layer)
is a stronger portfolio than one.
