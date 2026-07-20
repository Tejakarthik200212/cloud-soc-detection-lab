# Incident Report — INC-001: SSH Brute Force Against Public-Facing VM

**Analyst:** Tejakarthik Reddy Banka
**Date:** July 20, 2026
**Severity:** Medium
**Status:** Resolved



## 1\. Summary

Between 15:44 and 15:47 UTC on July 20, 2026, a simulated SSH brute-force attack was run against the victim VM (soc-project-victim, 20.165.194.78) from source IP 74.96.216.30. Wazuh's built-in rule (5763 - "brute force trying to get access") and a custom-authored detection rule (100010) both correctly identified the activity. No unauthorized access was gained; the account's real credentials were never compromised.



## 2\. Timeline (all times UTC)

|Time|Event|
|-|-|
|15:44:47 UTC|First failed SSH login attempt from 74.96.216.30 observed in auth.log|
|15:47:22 UTC|Last failed attempt in this initial burst; 16 total failures recorded within \~3 minutes|
|13:27:44|Custom Wazuh rule 100010 ("Possible SSH brute force attack") triggers on a subsequent test burst|
|13:28:12|Custom rule 100010 triggers a second time on continued failed attempts|

###### \*\*Note:\*\* auth.log timestamps are shown in UTC (server time); Wazuh dashboard timestamps may display in a different local timezone. Both refer to real events confirmed in their respective systems; exact timezone reconciliation was not performed for this lab exercise.

## 

## 3\. Detection

* **Detected by:** Two separate mechanisms confirmed the activity:

&#x20; 1. Wazuh's built-in rule 5763 ("sshd: brute force trying to get access"), which fired automatically using          Wazuh's default ruleset, with no custom configuration required.

&#x20; 2. A custom-authored Wazuh rule (ID 100010), written specifically for this environment, which triggers on 6+ failed SSH logins from the same source IP within a 2-minute window. This rule is mapped to MITRE ATT\&CK technique T1110 (Brute Force).

* **Data source:** sshd authentication logs, collected via the Wazuh agent installed on the victim VM, ingested through journald.
* **How discovered:** Proactive automated alerting (both default and custom Wazuh rules), confirmed via manual review of the Wazuh Threat Hunting dashboard and the VM's local auth.log.



## 4\. Analysis

* **Source IP:** 74.96.216.30 — this was the analyst's own residential IP address, used deliberately to simulate the attack against a lab environment owned by the same analyst. In a real incident, this IP would be checked against threat intelligence feeds to determine if it has a history of malicious activity.
* **Target:** victim VM (soc-project-victim), port 22 (SSH), user account `azureuser`
* \*\*Technique:\*\*MITRE ATT\&CK T1110 (Brute Force) — repeated password guessing against a valid, known username
* **Outcome:** Attack was unsuccessful. A total of 16 failed login attempts were recorded; no valid credentials were compromised, and no unauthorized session was established.
* **Why it was possible:** The Network Security Group (soc-project-victim-nsg) allowed inbound SSH (port 22) from any source address (0.0.0.0/0), and password authentication was temporarily enabled on the target VM for this exercise (normally disabled by default on Azure Ubuntu images in favor of key-based authentication only). See Section 6 for full root cause and Section 7 for remediation.



## 5\. Containment \& Response Actions Taken

1. 1\. Reviewed auth.log and the Wazuh Threat Hunting dashboard to confirm no successful authentication occurred during the attack window — no "Accepted password" entries were found for the affected account during or after the failed attempts.
2. 2\. Since this was a controlled lab exercise conducted by the system owner, no active containment (IP blocking, account lockout) was required. In a real incident, appropriate next steps would include: temporarily blocking the source IP at the NSG/firewall level, forcing a credential reset for the targeted account, and reviewing whether the same source IP attempted access against any other systems.
3. 3\. Re-disabled password authentication on the victim VM after testing, restoring it to key-based authentication only (its original, more secure default configuration).
4. 4\. Restricted the SSH NSG rule to allow access only from the analyst's known IP address, removing the previous 0.0.0.0/0 (any source) rule (documented in Section 7 - Remediation).



## 6\. Root Cause

The Network Security Group `soc-project-victim-nsg` contained an inbound rule (`AllowSSH`) permitting SSH traffic (port 22) from any source address (0.0.0.0/0), rather than being restricted to a specific, known set of trusted IP addresses. This rule was intentionally configured this way as part of the lab design, to create a realistic target for demonstrating a brute-force attack and its detection. In a production environment, this configuration would represent a genuine, high-priority misconfiguration.



A contributing factor was that password authentication was temporarily re-enabled on the target VM for this exercise; Azure's default Ubuntu images disable password authentication in favor of SSH key-based authentication, which significantly reduces brute-force risk under normal circumstances.



## 7\. Remediation / Recommendations

\- \[x] Restrict SSH NSG rule to the analyst's specific known IP address only, removing the 0.0.0.0/0 (any source) rule

Verified via: `az network nsg rule show` confirmed sourceAddressPrefix updated to 74.96.216.30/32 (previously "\*")

\- \[x] Re-disable password authentication on the victim VM, reverting to key-based authentication only

\- \[ ] Consider Azure Bastion or a jump-box architecture instead of exposing SSH directly to the public internet, even to a restricted IP range

\- \[x] Custom detection rule (100010) threshold set at 6 failed attempts within a 2-minute window; validated by testing against real attack traffic to confirm the rule fires reliably without excessive false-positive risk

\- \[ ] In a production environment: integrate threat intelligence feeds to automatically flag known-malicious source IPs

\- \[ ] In a production environment: configure automated response (e.g., temporary IP blocking) rather than relying solely on manual analyst review



## 8\. Lessons Learned

This exercise reinforced that open SSH access (0.0.0.0/0) is one of the most common and dangerous misconfigurations in cloud environments, and that even a simple, well-tuned detection rule can reliably catch this class of attack. Writing the custom rule (100010) also highlighted an important lesson in detection engineering: the rule initially failed to trigger because it was written against a specific underlying event ID (5716) that assumed traditional syslog-based logging, while this environment's logs were actually processed through journald and surfaced under a different event ID (5760). This was resolved by reviewing the actual generated events directly, rather than assuming the documented default event ID would apply in every environment — a reminder that detection rules should always be validated against real data in the specific environment they're deployed in, not just written from general documentation.

## 

