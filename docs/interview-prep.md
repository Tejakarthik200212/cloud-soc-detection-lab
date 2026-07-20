# Explain This Project (Interview Prep)

Use this to practice talking through your project out loud. For each piece:
what it is, why it's there, and how to answer the follow-up question an
interviewer would ask.

## 1. "Walk me through your project in 30 seconds"
> "I built a small cloud security lab on Azure to practice detection and
> incident response end-to-end. I deployed a deliberately vulnerable VM,
> turned on Azure's logging and threat-detection services, ran real attacks
> against my own environment — SSH brute force, port scanning, a SQL
> injection, and a misconfigured Blob storage container — and used a
> self-hosted Wazuh SIEM to detect them. Then I wrote formal incident
> reports and fixed the underlying misconfigurations."

## 2. Why Terraform instead of clicking around the Azure Portal?
**What it is:** Infrastructure as Code — you describe your infrastructure in
text files, and a tool builds it automatically and repeatably.
**Why it matters:** Real cloud teams don't build production infrastructure by
clicking buttons — that's error-prone and impossible to review or repeat.
Terraform means my environment is version-controlled, and I can tear it down
and rebuild it identically any time.
**Likely follow-up: "Why Terraform instead of Azure's own tool, ARM/Bicep?"**
> "Terraform is cloud-agnostic — the same tool and syntax work across AWS,
> Azure, and GCP, which made it worth learning once instead of learning a
> different IaC language per cloud. It's also extremely widely used in industry."

## 3. Why a VNet with NSGs instead of the default network?
**What it is:** A Virtual Network — your own isolated network inside Azure.
An NSG (Network Security Group) is the firewall attached to it.
**Why it matters:** Segmenting a network and controlling exactly what's
reachable from the internet is a fundamental security control. In this lab
everything's in one subnet for simplicity, but I can speak to how a
production setup would separate tiers (web, app, data) into different
subnets with tightly scoped NSGs between them.

## 4. Why Activity Log, NSG Flow Logs, and Defender for Cloud — aren't they redundant?
They cover different layers, and a real analyst needs to know which to check
for which question:
- **Activity Log** — "who did what, via the Azure control plane?" (e.g., who
  changed this storage container's permissions, who created this VM)
- **NSG Flow Logs** — "what network traffic moved in/out of my VMs?"
  (IP-level connection logs, independent of what app is running)
- **Defender for Cloud** — Azure's managed threat-detection and posture
  management service; it correlates signals automatically and raises
  recommendations/alerts without me writing any rules myself
- **Log Analytics Workspace** — not a detector itself, but the central place
  all of the above gets sent to, so I can search across all of them with one
  query language (KQL)

## 5. Why Wazuh specifically, on a cloud that has its own SIEM (Microsoft Sentinel)?
**What it is:** A free, open-source SIEM/XDR platform (log collection +
detection rules + dashboard).
**Why it matters:** I chose Wazuh because it's free and vendor-neutral, so I
could get hands-on SIEM operation experience — writing detection rules,
tuning thresholds, building dashboards — without a license cost. The core
concepts (log ingestion, correlation rules, alert tuning) transfer directly
to Sentinel, Splunk, or any other commercial SIEM; the skill is the
methodology, not the specific product. I'm also comfortable explaining that
Sentinel exists and is Azure's native option, and would be a natural next
tool to learn on the job.

## 6. Why did you attack your own lab instead of just reading about attacks?
Because detection engineering only makes sense once you've seen both sides.
Writing a detection rule for SSH brute force is much more meaningful once
you've run the actual attack and watched raw failed-login logs pile up — you
understand exactly what pattern you're trying to catch, and why a naive
"1 failed login = alert" rule would drown you in false positives.

## 7. Explain your SSH brute-force detection rule specifically
> "I wrote a custom Wazuh rule that triggers when 6 or more failed SSH logins
> occur from the same source IP within a 2-minute window. I built it on top
> of Wazuh's existing rule for a single failed password attempt, using a
> frequency/timeframe condition so it correlates multiple events instead of
> alerting on every single failure — which is how you avoid alert fatigue in
> a real SOC. I also mapped it to MITRE ATT&CK technique T1110 so it's
> immediately clear what tactic it represents."

**Likely follow-up: "Why 6 attempts in 2 minutes, why not 3, why not 20?"**
> "It's a tuning tradeoff — too sensitive and you get false positives from a
> user who mistypes their password a few times; too loose and you miss slow,
> deliberate brute-forcing. 6/2min is a reasonable starting threshold that
> I'd refine using real baseline traffic in a production environment."

## 8. What's MITRE ATT&CK and why did you use it?
A publicly maintained knowledge base that catalogs real-world attacker
techniques with unique IDs (e.g., T1110 = Brute Force, T1046 = Network
Service Discovery). SOC teams use it as shared vocabulary — mapping your
detections to ATT&CK IDs makes it instantly clear to any other analyst what
technique an alert represents, and helps identify gaps in detection coverage.

## 9. Explain the Blob storage misconfiguration scenario
> "I intentionally made a Blob storage container public to simulate the most
> common real-world cloud breach cause — misconfigured storage. I found it
> two ways: the Azure Activity Log showed the exact timestamp the permission
> changed from private to public, and Defender for Cloud flagged it as a
> recommendation. I then remediated it by resetting access to private and
> documented the before/after."

## 10. What would you do differently / what are the limitations of this lab?
Good to have a real answer ready — interviewers respect honest self-critique:
- Single-agent, single-analyst lab — no real user/traffic baseline to tune
  detection thresholds against realistically
- Used Defender for Cloud's Free tier rather than Standard, so I didn't get
  the full advanced threat-detection feature set — I know that tradeoff exists
- No SOAR/automated response — alerts were reviewed manually rather than auto-remediated
- Access stayed broad (Owner/Contributor) for lab convenience rather than fully least-privilege RBAC
- No log retention/archival strategy, which a production SOC would need for compliance

## 11. Be ready to just narrate a screenshot
Pull up your Wazuh alert or Activity Log screenshot and practice describing
it out loud in 2-3 sentences without notes. If you can do that comfortably,
you're ready.
