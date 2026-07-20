# Cloud SOC Detection Lab — Azure

A hands-on mini Security Operations Center built on Microsoft Azure: a deliberately
vulnerable target environment, real simulated attacks against it, a self-hosted
Wazuh SIEM detecting them, and full incident response documentation — built to
develop and demonstrate practical cloud security and detection engineering skills.

!\[Architecture Diagram](docs/architecture-diagram.png)



## What this project demonstrates

* **Infrastructure as Code** — entire environment (VNet, NSGs, VMs, storage,
logging) provisioned and torn down with Terraform
* **SIEM deployment and operation** — installed, configured, and tuned a
self-hosted Wazuh SIEM, including writing and debugging a custom detection rule
* **Offensive security fundamentals** — performed reconnaissance (nmap), SSH
brute-force, SQL injection, and cloud storage misconfiguration against a
self-owned lab environment
* **Detection engineering** — validated that both Wazuh's default ruleset and a
custom-authored rule correctly detected the brute-force attack, and diagnosed
a real rule-ID mismatch between documentation and actual system behavior
* **Cloud security monitoring** — configured and evaluated Azure Activity Log,
Log Analytics, and Microsoft Defender for Cloud, including identifying and
documenting real detection coverage gaps (Free-tier evaluation delay,
data-plane vs. control-plane logging limitations)
* **Incident response documentation** — authored two full incident reports
covering distinct attack types, following a standard IR structure (summary,
timeline, detection, analysis, containment, root cause, remediation, lessons
learned)
* **Hardening and remediation** — restricted NSG rules to least-privilege
access, restored a public storage container to private, and documented a
least-privilege access model gap

## Architecture

Two Azure VMs inside a segmented Virtual Network:

* **Victim VM** — runs OWASP Juice Shop (an intentionally vulnerable web app)
and is the target of all four attacks
* **Wazuh SIEM VM** — runs the Wazuh manager, indexer, and dashboard; receives
logs from the victim VM's Wazuh agent

Supporting Azure-native monitoring: Activity Log, a Log Analytics Workspace,
Microsoft Defender for Cloud, and a storage account (including a deliberately
misconfigured demo container).

Full diagram above; see `docs/architecture-diagram.png`.

## Attacks simulated

|#|Attack|Tool/Method|MITRE ATT\&CK|
|-|-|-|-|
|1|Reconnaissance / port scan|nmap|T1046|
|2|SSH brute force|Manual + scripted repeated login attempts|T1110|
|3|SQL injection (auth bypass)|`' OR 1=1--` against Juice Shop login|—|
|4|Cloud storage misconfiguration|Azure CLI (`set-permission`) + curl|T1530|

## Detection results

* Wazuh's built-in ruleset detected the brute-force attack automatically
(rule 5763 — "possible breakin attempt")
* A custom-authored Wazuh rule (ID 100010) was written to specifically alert
on 6+ failed SSH logins within a 2-minute window, mapped to MITRE ATT\&CK
T1110
* The custom rule initially failed to fire due to an event-ID mismatch
(documentation assumed traditional syslog event 5716; this environment's
journald-based logging produced event 5760 instead) — diagnosed and fixed
by validating against real system output rather than assuming documented
defaults
* The storage misconfiguration was confirmed via direct verification; Defender
for Cloud (Free tier) did not surface a recommendation within the observation
window, and Activity Log did not capture the change since it occurred at the
data-plane level — both documented as real, honest detection coverage gaps

## Incident reports

* [`docs/incident-report-ssh-bruteforce.md`](docs/incident-report-ssh-bruteforce.md)
* [`docs/incident-report-blob-exposure.md`](docs/incident-report-blob-exposure.md)

## How this was built

Full step-by-step build documentation, including exact commands and
troubleshooting notes, is in [`docs/`](docs/) — see `phase-0.md` through
`phase-10.md`. This project was built with zero prior Azure/Terraform/Wazuh
experience; the phase docs and an [interview-prep guide](docs/interview-prep.md)
reflect real setup, debugging, and learning along the way, including working
through VM-size retirements, region capacity limits, agent/manager version
mismatches, and networking issues — genuine troubleshooting experience, not a
scripted walkthrough.

## Tech stack

Azure (VMs, VNet/NSG, Storage, Log Analytics, Defender for Cloud) · Terraform ·
Wazuh · Docker · OWASP Juice Shop · nmap

## Cost

Built to stay near-$0 using Azure Free Tier where possible; one VM was
upsized from a free-tier size to `Standard\\\_B2s\\\_v2` (a few cents/hour) after
confirming the free-tier size lacked sufficient RAM for the Wazuh indexer
component — documented as a real infrastructure sizing decision.

powershell -Command "Add-Content README.md \\"`n## Note on Terraform setup`n`nThis repo intentionally excludes 'terraform/variables.tf' and 'terraform/terraform.tfvars'. To reuse this project, create your own 'variables.tf' declaring 'subscription\_id', 'location', and 'my\_ip' as string variables, and your own 'terraform.tfvars' supplying your real values. See the phase docs (docs/phase-1.md) for the exact variable names and format expected.\\""

