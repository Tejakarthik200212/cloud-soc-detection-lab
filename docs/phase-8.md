# Phase 8 — Harden and Remediate

Now fix everything you deliberately broke, and prove you fixed it.

## Fix 1 — Re-secure the public Blob container
```bash
az storage container set-permission \
  --account-name <storage_account_name> \
  --name customer-data \
  --public-access off \
  --auth-mode login
```
Confirm it's no longer accessible:
```bash
curl https://<storage_account_name>.blob.core.windows.net/customer-data/sample-customer-export.csv
```
You should now get a `ResourceNotFound` / access error. Screenshot this
before/after pair.

## Fix 2 — Restrict SSH on the victim NSG
Open `terraform/network.tf`, find the `azurerm_network_security_group.victim`
block's `AllowSSH` rule, and change `source_address_prefix` from `"*"` to
your own IP (same format as `my_ip` in your `terraform.tfvars`). Then:
```bash
cd terraform
terraform apply
```
Screenshot the NSG rule before and after in the Azure Portal (search **Network
security groups** → your victim NSG → **Inbound security rules**) for your report.

## Fix 3 — Run a free CSPM scan and fix one more finding
Microsoft Defender for Cloud already gave you free recommendations in Phase 6
— go back to **Recommendations** and pick 1-2 to actually fix (common ones:
"Management ports should be closed," "Disk encryption should be enabled").
Document the before/after for your report.

Optionally, install **ScoutSuite** (free, open-source, multi-cloud security
auditing tool) for a second opinion:
```bash
pip install scoutsuite
scout azure
```

## Fix 4 — Tighten access (least privilege)
In Azure, note that your own account likely has broad **Owner** or
**Contributor** access on the subscription — fine for building this lab, but
in your write-up, describe what a least-privilege **custom RBAC role** would
look like for a "read-only security analyst": read access to Log Analytics,
Defender for Cloud, and Activity Log, with no write/delete permissions
anywhere. You don't need to actually create this role for the lab, but being
able to explain the concept clearly is what matters in an interview.

---
✅ **Checkpoint:** Container is private again, SSH is restricted, and you
have at least one Defender for Cloud finding fixed with before/after
evidence. Move on to `docs/phase-9.md` to package this for your resume/GitHub.
