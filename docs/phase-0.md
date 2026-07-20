# Phase 0 — Azure Account Safety Setup

**Goal:** secure your account, know how to check costs, have your login tools ready.

## Step 1 — Sign up and enable MFA
1. Go to https://azure.microsoft.com/free and create your account.
2. Once logged into https://portal.azure.com, click your account icon (top
   right) → check that Multi-Factor Authentication is set up (Azure usually
   requires this during signup already — if it asks you to set it up, use
   an authenticator app like Google Authenticator or Microsoft Authenticator).

## Step 2 — Confirm your spending limit is ON (this is what makes the project $0-risk)
New Azure free accounts have a **spending limit** turned on by default, equal
to your $200 credit. This is different from a budget alert — a spending limit
doesn't just warn you, it makes it *physically impossible* to be charged: if
you ever hit the limit, Azure automatically switches your resources off for
the rest of the billing period instead of charging your card.

1. In the Azure Portal search bar, type **Subscriptions** and open your subscription.
2. Look for a banner near the top mentioning your spending limit — it should
   say it's active/enabled.
3. **Do not click "Upgrade" or "Remove spending limit" at any point in this
   project.** That single action is the only thing that would expose you to
   real charges. As long as you leave it alone, you cannot be billed.

## Step 3 — Also set a spending alert as a heads-up (belt and suspenders)
1. Search **Cost Management** → open it.
2. Left sidebar → **Budgets** → **Add** → set a monthly budget of $5-10 →
   add your email as an alert recipient at 80% and 100% thresholds.
This won't stop charges by itself (the spending limit in Step 2 does that) —
it just emails you early so you're never surprised.

## Step 4 — Install and log into the Azure CLI
On your laptop terminal:
```bash
az login
```
This opens a browser window — log in with your Azure account. Once done,
your terminal is authenticated.

Confirm it worked:
```bash
az account show
```
You should see your subscription name and ID printed back.

## Step 5 — Note your Subscription ID
```bash
az account list --output table
```
Copy the **SubscriptionId** value — you'll need it in Phase 1's Terraform config.

## Step 6 — Generate an SSH key pair (you'll need this to log into your VMs)
```bash
ssh-keygen -t rsa -b 4096 -f ./soc-project-key -N ""
```
This creates two files: `soc-project-key` (private — never share this) and
`soc-project-key.pub` (public — this is what gets uploaded to Azure).
Keep both in your project folder. **Never commit the private one (no `.pub`) to GitHub.**

---
✅ **Checkpoint:** `az account show` prints your account info, and you have
`soc-project-key` + `soc-project-key.pub` files. Move on to `docs/phase-1.md`.
