# Phase 10 — Tear Down (DO THIS EVERY TIME YOU STOP FOR THE DAY)

## Option A — Fully destroy everything (use when done with the project, or between sessions)
```bash
cd terraform
terraform destroy
```
Type `yes` when prompted. This deletes the VMs, VNet, storage account, Log
Analytics workspace — everything Terraform created, including the whole
resource group. Takes 3-5 minutes.

**Before your final destroy**, make sure you've already:
- Taken all screenshots you need
- Downloaded/copied your incident reports and Wazuh custom_rules.xml
  (already saved locally in this repo, so you're fine)
- Pushed everything to GitHub (Phase 9)

## Option B — Just deallocate the VMs without deleting everything (cheaper pause, keeps your setup)
```bash
az vm deallocate --resource-group soc-project-rg --name soc-project-victim
az vm deallocate --resource-group soc-project-rg --name soc-project-wazuh-siem
```
Deallocated VMs don't charge for compute, but you'll still pay a small
amount for attached disks and the static public IPs (a few cents/day) —
much cheaper than running, but Option A is $0.

To resume later:
```bash
az vm start --resource-group soc-project-rg --name soc-project-victim
az vm start --resource-group soc-project-rg --name soc-project-wazuh-siem
```
Since we used **Static** public IPs in Terraform, your IP addresses stay the
same across stop/start — unlike the AWS version, you won't need to
re-fetch them each time.

## Final check — confirm nothing is still running/costing money
```bash
az vm list -d --resource-group soc-project-rg --output table
```
Everything should show `VM deallocated` (Option B) or the whole resource
group should be gone (Option A, confirm with `az group show --name soc-project-rg`
which should error "not found").

Also check Azure Portal → **Cost Management** → make sure no unexpected
charges are accruing after a day or two.
