# Phase 3 — Install the SIEM (Wazuh)

## Step 1 — SSH into your Wazuh VM
From your project folder (where `soc-project-key` lives):
```bash
ssh -i soc-project-key azureuser@<wazuh_public_ip>
```
Type `yes` if asked about fingerprint. Replace `<wazuh_public_ip>` with your
real output from Phase 1.

## Step 2 — Copy the install script over and run it
From your **laptop**, in a new terminal tab (keep the SSH session open in the other):
```bash
scp -i soc-project-key wazuh/install-wazuh-manager.sh azureuser@<wazuh_public_ip>:~
```
Then back in your **SSH session**:
```bash
chmod +x install-wazuh-manager.sh
./install-wazuh-manager.sh
```
This takes 10-20 minutes (slower than usual since we're on a free `Standard_B1s`
VM with swap space instead of a bigger paid one — that's expected, let it finish).
**When it finishes, scroll up in your terminal** — the installer prints an
auto-generated admin password near the top of the output. Copy it now.

## Step 3 — Log into the Wazuh dashboard
1. Open your browser to `https://<wazuh_public_ip>` (yes, https — your browser
   will warn about a self-signed certificate; click "Advanced" → "Proceed").
2. Username: `admin`, Password: the one you copied in Step 2.
3. You should see the Wazuh dashboard home screen. No agents yet — that's next.

---
✅ **Checkpoint:** You can log into the Wazuh web dashboard. Move on to
`docs/phase-4.md` to set up the vulnerable target app, then come back and
connect it as an agent.
