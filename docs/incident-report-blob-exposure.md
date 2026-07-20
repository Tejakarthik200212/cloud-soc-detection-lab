# Incident Report — INC-002: Public Blob Storage Container Exposure



**Analyst:** Tejakarthik Reddy Banka
**Date:** July 20, 2026
**Severity:** High 
**Status:** Resolved



## 1\. Summary

On July 20, 2026, the Blob storage container `customer-data` (within storage account `socprojectlogs1a5e8300`) was deliberately reconfigured from private to public access as part of a controlled security exercise, simulating one of the most common real-world cloud misconfigurations. The exposure was confirmed by successfully retrieving the container's contents via an unauthenticated HTTP request. The container was subsequently restored to private access.

## 2\. Timeline (all times UTC)

|Event|Detail|
|-|-|
|Container created|Storage container `customer-data` created via Terraform with `container\_access\_type = "private"` (Phase 1) — contained one sample file, `sample-customer-export.csv`|
|Permission changed|Container access level changed from private to public using: `az storage container set-permission --account-name socprojectlogs1a5e8300 --name customer-data --public-access blob --auth-mode key`|
|Exposure confirmed|Unauthenticated retrieval of the file succeeded: `curl https://socprojectlogs1a5e8300.blob.core.windows.net/customer-data/sample-customer-export.csv` returned the full file contents with no login required|
|Remediation (pending)|Container to be restored to private access in Phase 8|

##### 

## 3\. Detection

* **Detected by:**This exposure was confirmed manually, via direct verification (successful unauthenticated `curl` request), rather than by automated cloud-native detection.
* **Automated detection attempted:** Both Microsoft Defender for Cloud (Free tier) and Azure Activity Log were checked following the change:

&#x20; - Defender for Cloud's Recommendations page showed 0 findings related to this exposure at the time of review. This is a known limitation of the Free tier, which evaluates on a slower cycle than the paid Standard tier and may take several hours to surface new misconfigurations.

&#x20; - Azure Activity Log did not capture the specific permission-change event, because the change was made using the storage account's access key directly (`--auth-mode key`), which operates at the data-plane level. Activity Log primarily captures control-plane operations (e.g., resource creation, RBAC-based configuration changes) and does not log this type of data-plane action by default; capturing it would require enabling Storage Analytics or diagnostic logging on the blob service specifically, which was not configured in this environment.

* **How discovered:** Manual verification by the analyst who performed the change, immediately following the misconfiguration.



## 4\. Analysis



* **Affected resource:** Blob storage container `customer-data`, within storage account `socprojectlogs1a5e8300`
* **Data exposed:** One sample file (`sample-customer-export.csv`) containing simulated customer data (name, email, ID) — fictitious data created for this exercise, not real personal information
* **Technique:** This maps to a general cloud misconfiguration pattern rather than a specific MITRE ATT\&CK technique; the closest related technique is T1530 (Data from Cloud Storage), which describes an adversary accessing data directly from misconfigured or exposed cloud storage
* **Outcome:** The file was successfully retrieved by an unauthenticated party (the analyst, simulating an external attacker), confirming genuine public exposure of the container's contents
* **Why it was possible:** The container's access level was explicitly changed from "private" to "public (blob)" via the Azure CLI, removing the default access restriction that would otherwise require authentication (a valid storage account key, SAS token, or appropriate Azure AD role) to read its contents.



## 5\. Containment \& Response Actions Taken

1\. Confirmed the specific scope of exposure — only one file (`sample-customer-export.csv`) existed within the affected container, limiting the blast radius of this particular incident.

2\. Restored the container's access level from "public" back to "private" using `az storage container set-permission --account-name socprojectlogs1a5e8300 --name customer-data --public-access off --auth-mode key` (documented in Phase 8 hardening).

3\. Verified remediation by re-attempting the same unauthenticated `curl` request and confirming it now returns an access-denied error rather than the file contents.

4\. In a real incident, additional response steps would include: reviewing storage account access logs (if diagnostic logging were enabled) to determine whether any other party accessed the data during the exposure window, and notifying any relevant stakeholders if real customer data had been involved.



## 6\. Root Cause

The Blob storage container's access level was explicitly and manually changed from "private" to "public (blob)" via an authenticated Azure CLI command, using the storage account's access key. This was a deliberate configuration change made for this exercise, simulating a common real-world error where a developer or administrator changes a container's access level (often for convenience during testing or development) and fails to revert it afterward, leaving sensitive data exposed to the public internet indefinitely.



Contributing factors that would make this type of misconfiguration harder to catch in a real environment:

\- Defender for Cloud's Free tier does not provide rapid, real-time alerting for this class of misconfiguration

\- Activity Log does not capture data-plane operations (like this one) without additional diagnostic logging configuration



## 7\. Remediation / Recommendations

* &#x20;\[x] Restore container access level to private (see Section 5, Phase 8 hardening)
* &#x20;\[ ] Enable diagnostic logging / Storage Analytics on the storage account, so future data-plane access changes are captured in a searchable log
* &#x20;\[ ] Upgrade Defender for Cloud to Standard tier (in a production environment) for faster, more comprehensive misconfiguration detection
* &#x20;\[ ] Implement Azure Policy to prevent storage containers from being set to public access at all, rather than relying on manual review to catch it after the fact
* &#x20;\[ ] Apply least-privilege access: use scoped SAS tokens or Azure AD-based RBAC for legitimate access needs, rather than relying on the full storage account key
* &#x20;\[x] Documented this incident and root cause for team awareness and lessons learned



## 8\. Lessons Learned

This exercise demonstrated that cloud storage misconfigurations can be both extremely easy to create and surprisingly difficult to detect automatically. Even with cloud-native security tools like Microsoft Defender for Cloud enabled, a Free-tier configuration meant this exposure wasn't flagged in a timely manner, and standard Activity Log monitoring didn't capture the change at all, since it occurred at the data-plane level rather than the control-plane level Activity Log is designed to track. This reinforced an important lesson: logging and detection coverage should never be assumed — they need to be deliberately verified against the specific type of action you're trying to catch, since seemingly comprehensive tools like Activity Log can have meaningful blind spots for certain categories of activity.



## 

