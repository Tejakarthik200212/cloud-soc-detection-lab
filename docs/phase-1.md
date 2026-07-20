# Phase 1 — Deploy the Environment with Terraform

Everything is already written for you in `terraform/`:
- `network.tf` — resource group, VNet, subnet, two NSGs (firewalls)
- `instances.tf` — the victim VM and the Wazuh SIEM VM (both free-tier eligible)
- `logging.tf` — Log Analytics Workspace, Activity Log forwarding, NSG Flow
  Logs, Defender for Cloud, and the storage account + demo container
- `outputs.tf` — prints the IPs and names you'll need afterward

## Step 1 — Get your IP address
Go to https://checkip.amazonaws.com in your browser (this just tells you your
IP, it works fine even though the URL says amazonaws). Copy the address shown.

## Step 2 — Create your variables file
In the `terraform/` folder, create `terraform.tfvars`:
```
subscription_id = "PASTE_YOUR_SUBSCRIPTION_ID_HERE"
my_ip           = "PASTE_YOUR_IP_HERE/32"
```
(Subscription ID is from Phase 0 Step 4. Keep the `/32` — it means "exactly this one address.")

## Step 3 — Initialize and deploy
```bash
cd terraform
terraform init
```
Downloads the Azure plugin. You should see "Terraform has been successfully initialized!"

```bash
terraform plan
```
Shows you everything it's about to create — read through it, expect roughly
20-25 resources.

```bash
terraform apply
```
Type `yes` when prompted. Takes about 5-8 minutes (a bit longer than AWS —
Azure VM provisioning is typically slower).

## Step 4 — Save your outputs
When it finishes:
```
victim_public_ip = "20.xxx.xxx.xxx"
wazuh_public_ip = "20.xxx.xxx.xxx"
storage_account_name = "socprojectlogsxxxxxxxx"
demo_container_name = "customer-data"
log_analytics_workspace_name = "soc-project-logs"
```
**Copy these into a text file** — you'll need them constantly. If you ever
lose them, run `terraform output` again from the `terraform/` folder.

---
✅ **Checkpoint:** `terraform apply` finished with no errors, and you have
your five output values saved. Move on to `docs/phase-2.md`.

## Troubleshooting
- **"AuthorizationFailed" error** → re-run `az login` and make sure you're
  logged in with the right account (`az account show`).
- **"The subscription is not registered to use namespace..."** → run
  `az provider register --namespace Microsoft.Compute` (and similarly for
  `Microsoft.Network`, `Microsoft.Storage`, `Microsoft.OperationalInsights`,
  `Microsoft.Security`), then retry `terraform apply`.
- **Storage account name error ("already exists" / invalid characters)** →
  storage account names must be globally unique across all of Azure and
  lowercase-only. If it clashes, edit the `name` line in `logging.tf` under
  `azurerm_storage_account.main` to add a few random digits.
- **Stuck / made a mistake** → run `terraform destroy`, type `yes`, and
  start Phase 1 over.
