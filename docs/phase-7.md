# Phase 7 — Write the Incident Report

This is the artifact hiring managers weight most heavily, because it proves
you can *communicate* a security finding, not just click through dashboards.

## Step 1
Copy `docs/incident-report-template.md` into two new files:
```bash
cp docs/incident-report-template.md docs/incident-report-ssh-bruteforce.md
cp docs/incident-report-template.md docs/incident-report-blob-exposure.md
```

## Step 2
Fill in `incident-report-ssh-bruteforce.md` using your real screenshots/
timestamps from Phases 5-6 (the hydra attack + Wazuh rule 100010 alert).

## Step 3
Fill in `incident-report-blob-exposure.md` using your Activity Log entry
and Defender for Cloud recommendation for the public container (Attack 4).

## Tips for writing these well
- Use **exact timestamps** from your logs, not "around 2pm."
- Write the Summary section last, after you've filled in the details.
- Keep sentences short and factual. Real incident reports are dry and
  precise on purpose.
- Reference the actual MITRE ATT&CK technique ID (T1110, T1046, etc) — this
  single detail signals professional-level familiarity with the framework.

---
✅ **Checkpoint:** Two completed incident reports saved in `docs/`. Move on to
`docs/phase-8.md` to fix what you found.
