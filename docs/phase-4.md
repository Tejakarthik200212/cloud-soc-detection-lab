# Phase 4 — Deploy the Vulnerable Target App + Connect the Agent

## Step 1 — SSH into your victim VM
```bash
ssh -i soc-project-key azureuser@<victim_public_ip>
```

## Step 2 — Install Docker
```bash
sudo apt-get update -y
sudo apt-get install -y docker.io
sudo systemctl enable --now docker
```

## Step 3 — Run OWASP Juice Shop (an intentionally vulnerable web app)
```bash
sudo docker run -d -p 3000:3000 --restart unless-stopped bkimminich/juice-shop
```
Visit `http://<victim_public_ip>:3000` in your browser — you should see the
Juice Shop storefront. This is your target for Phase 5.

## Step 4 — Install the Wazuh agent on this VM
Still on your **laptop** (new terminal tab), copy the agent script over:
```bash
scp -i soc-project-key wazuh/install-wazuh-agent.sh azureuser@<victim_public_ip>:~
```
Back in your **SSH session on the victim VM**:
```bash
chmod +x install-wazuh-agent.sh
./install-wazuh-agent.sh <wazuh_public_ip>
```
(use your actual Wazuh manager IP from Phase 1's output)

## Step 5 — Confirm the agent shows up
In the Wazuh dashboard (https://<wazuh_public_ip>) → left menu → **Agents**.
You should see your victim VM listed with status **Active**. If it says
"Never connected," wait a minute and refresh.

---
✅ **Checkpoint:** Juice Shop loads in your browser, and the victim VM shows
as an Active agent in Wazuh. Move on to `docs/phase-5.md` — time to attack it.
