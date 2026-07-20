# Phase 2 — Verify Logging Is Working

Terraform already turned on Activity Log forwarding, NSG Flow Logs, and
Defender for Cloud in Phase 1. This phase confirms they're working and gets
you comfortable navigating them — you'll reference these in your incident report.

## Step 1 — Confirm the Activity Log is flowing
1. Azure Portal → search **Log Analytics workspaces** → click your workspace
   (from your `log_analytics_workspace_name` output).
2. Left sidebar → **Logs**. This opens a query editor (uses a language called
   KQL — Kusto Query Language, Azure's log search language).
3. Run this query:
   ```
   AzureActivity
   | take 20
   ```
4. You should see recent events — things like the resources Terraform just
   created. Click any row to see who did it, when, and from where.

## Step 2 — Confirm Defender for Cloud is enabled
1. Search **Microsoft Defender for Cloud** → **Overview**.
2. You'll see a "secure score" and resource coverage. It may say "no
   recommendations yet" for a freshly built environment — that's expected.

## Step 3 — Confirm NSG Flow Logs are recording
1. Search **Network Watcher** → left sidebar → **NSG flow logs**.
2. Click on your victim NSG's flow log → confirm status shows **Enabled**.
3. It can take 5-10 minutes for the first flow log data to actually land in
   storage — that's normal, don't worry if it's empty right away.

## Step 4 — Confirm logs are landing in your storage account
```bash
az storage blob list --account-name <storage_account_name> --container-name insights-logs-networksecuritygroupflowevent --auth-mode login --output table
```
(replace `<storage_account_name>` with your Phase 1 output). If this errors
saying the container doesn't exist yet, wait ~10 more minutes and retry —
Azure creates that container automatically once the first flow log event lands.

---
✅ **Checkpoint:** You've run a KQL query and seen real Activity Log events,
and confirmed Defender for Cloud is active. Move to `docs/phase-3.md` to
install the SIEM.
