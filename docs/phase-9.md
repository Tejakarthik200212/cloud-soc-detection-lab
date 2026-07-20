# Phase 9 — Package It for GitHub and Your Resume

## Step 1 — Clean up before publishing
**Never commit these to GitHub:**
- `soc-project-key` (your SSH private key — the `.pub` file is fine to share, the one without `.pub` is not)
- `terraform.tfvars` (contains your subscription ID and home IP)
- `.terraform/` folder and `terraform.tfstate*` files
- Any Azure credentials

Create a `.gitignore` in the project root:
```
soc-project-key
terraform.tfvars
.terraform/
terraform.tfstate
terraform.tfstate.backup
*.log
```

## Step 2 — Build the architecture diagram
Use https://app.diagrams.net (free, no signup needed) to draw:
- Your VNet/subnet
- Victim VM + Wazuh VM
- Arrows showing: attacker traffic → victim, victim logs → Wazuh,
  Activity Log/NSG Flow Logs/Defender → Log Analytics Workspace
- Export as PNG, save as `docs/architecture-diagram.png`

## Step 3 — Write the top-level README properly
Replace the placeholder README with a project summary that includes:
1. One paragraph: what this project is and why you built it
2. The architecture diagram
3. Key skills demonstrated (bullet list)
4. Screenshots: the Wazuh alert firing, the Activity Log/Defender finding, before/after hardening
5. Link to both incident reports
6. "How to reproduce" section linking to your phase docs

## Step 4 — Push to GitHub
```bash
git init
git add .
git commit -m "Cloud SOC lab: Azure + Wazuh SIEM + detection engineering + IR reports"
git remote add origin https://github.com/YOUR_USERNAME/cloud-soc-lab-azure.git
git push -u origin main
```

## Step 5 — Resume bullets (copy/adapt these)
- "Designed and deployed a cloud SOC lab on Azure (VNet, NSGs, Activity Log,
  NSG Flow Logs, Defender for Cloud) integrated with a self-hosted Wazuh SIEM
  for centralized log collection and detection."
- "Simulated MITRE ATT&CK techniques (T1110 Brute Force, T1046 Network
  Service Discovery) against a lab environment and authored custom Wazuh
  detection rules that reduced alert-to-detection time to under 2 minutes."
- "Investigated and remediated a simulated Blob storage exposure using
  Azure Activity Log and Defender for Cloud, producing a full incident
  report from detection through remediation."
- "Used Microsoft Defender for Cloud and ScoutSuite to audit the environment
  and remediated identified misconfigurations, applying least-privilege RBAC principles."
- "Automated environment provisioning using Terraform (Infrastructure as Code) on Azure."

## Step 6 (optional, high value) — Write a short blog post
Post it on LinkedIn or a free Medium/Dev.to blog: 400-600 words, written for
a hiring manager who has 2 minutes to read it.

---
✅ **Checkpoint:** Repo is live on GitHub with clean structure, no secrets, a
diagram, and screenshots. Resume bullets drafted. Move to `docs/phase-10.md`
to shut everything down.
