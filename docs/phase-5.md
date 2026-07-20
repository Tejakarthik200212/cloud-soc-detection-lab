# Phase 5 — Simulate Attacks Against Your Own Lab

**Rule: only ever run these against infrastructure you own — this lab.**
Running these tools against anything else is illegal. You're about to
generate real, non-simulated logs and alerts by actually attacking your own
vulnerable app, which is exactly what makes this project credible on a resume.

Run all commands below from your **laptop's terminal** (not inside any VM),
unless noted otherwise.

## Attack 1 — Port scan (reconnaissance)
Install nmap if needed (`sudo apt install nmap` / `brew install nmap`).
```bash
nmap -sV -Pn <victim_public_ip>
```
This is the first thing a real attacker does — find out what's running.
You should see ports 22 (SSH) and 3000 (Juice Shop) open.

## Attack 2 — SSH brute force
Install hydra (`sudo apt install hydra` / `brew install hydra`).
```bash
hydra -l azureuser -P /usr/share/wordlists/rockyou.txt ssh://<victim_public_ip> -t 4
```
(If you don't have rockyou.txt, any small text file with one password-guess
per line works fine — the point is generating repeated failed-login attempts,
not actually breaking in.) Let it run a few minutes, then Ctrl+C.

## Attack 3 — Web app attack (SQL injection)
1. Go to `http://<victim_public_ip>:3000` in your browser.
2. Juice Shop has a built-in scoreboard of challenges at
   `http://<victim_public_ip>:3000/#/score-board` — complete the **SQL
   Injection** login-bypass challenge. This generates realistic
   malicious-payload traffic in your logs.

## Attack 4 — Cloud misconfiguration (public Blob container)
This simulates the single most common real-world cloud breach cause.
```bash
az storage container set-permission \
  --account-name <storage_account_name> \
  --name customer-data \
  --public-access blob \
  --auth-mode login
```
Then confirm it's actually public:
```bash
curl https://<storage_account_name>.blob.core.windows.net/customer-data/sample-customer-export.csv
```
You should see the CSV content print out — meaning anyone on the internet
could have read it. **Leave it public for now** — you need Defender for
Cloud / Activity Log to catch it in Phase 6. You'll fix it in Phase 8.

## Record everything as you go
For each attack, note down (you'll need this for Phase 7):
- Exact timestamp (UTC) you ran it
- Exact command you ran
- A screenshot of the terminal output

---
✅ **Checkpoint:** You've run all four attacks and taken notes/screenshots.
Move on to `docs/phase-6.md` to see what your SIEM caught.
