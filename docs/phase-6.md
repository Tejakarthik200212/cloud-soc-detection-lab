# Phase 6 — Detect the Attacks

## Step 1 — Look at what Wazuh already caught, out of the box
Wazuh dashboard → left menu → **Threat Hunting** (or **Security Events**).
Filter by your victim agent. You should already see events for the failed
SSH logins from Attack 2, even before adding custom rules — Wazuh ships with
default SSH-monitoring rules.

## Step 2 — Add the custom detection rule
SSH into the **Wazuh manager** VM:
```bash
ssh -i soc-project-key azureuser@<wazuh_public_ip>
```
Copy the rule file over (from your laptop, new terminal tab):
```bash
scp -i soc-project-key wazuh/custom_rules.xml azureuser@<wazuh_public_ip>:~
```
Back on the Wazuh VM:
```bash
sudo cp custom_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo systemctl restart wazuh-manager
```

## Step 3 — Re-run the SSH brute force attack and watch
Go back to your laptop and run the hydra command from Phase 5 again. Then in
the Wazuh dashboard → **Threat Hunting**, search for `rule.id: 100010`.
Within a couple minutes you should see your custom alert: **"Possible SSH
brute force attack"** at severity level 10, tagged with MITRE technique
T1110. Screenshot this — it's one of your best resume artifacts.

## Step 4 — Check the Activity Log / Defender for Cloud for the Blob misconfiguration
1. Azure Portal → your **Log Analytics workspace** → **Logs** → run:
   ```
   AzureActivity
   | where OperationNameValue contains "storage"
   | order by TimeGenerated desc
   ```
   You should see the `SetContainerAcl` (or similar) event from Attack 4,
   with an exact timestamp — this is your proof of when the container went public.
2. **Microsoft Defender for Cloud** → **Recommendations** → look for something
   like "Storage accounts should restrict network access" or similar publicly
   accessible storage findings (may take up to an hour to appear on the Free
   tier — Standard tier alerts faster; note this tradeoff in your write-up).

## Step 5 (optional but impressive) — Set up an alert
Log Analytics workspace → **Alerts** → **New alert rule** → base it on your
KQL query from Step 4, so a public-container event pages you automatically.
Mentioning "configured real-time alerting" is a strong resume line.

---
✅ **Checkpoint:** You have screenshots of: (1) your custom Wazuh alert
firing on the brute force, (2) the Activity Log entry showing the container
permission change, (3) any Defender for Cloud recommendation that appeared.
Move on to `docs/phase-7.md` to write it all up.
