#!/bin/bash
# Run this ON the VICTIM Azure VM (after SSH-ing into it), not on your laptop.
# Usage: ./install-wazuh-agent.sh <WAZUH_MANAGER_PRIVATE_OR_PUBLIC_IP>
set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <wazuh_manager_ip>"
  exit 1
fi

WAZUH_MANAGER_IP=$1

echo "== Adding Wazuh repo =="
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
sudo chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt-get update -y

echo "== Installing Wazuh agent, pointed at manager $WAZUH_MANAGER_IP =="
sudo WAZUH_MANAGER="$WAZUH_MANAGER_IP" apt-get install -y wazuh-agent

echo "== Starting agent =="
sudo systemctl daemon-reload
sudo systemctl enable wazuh-agent
sudo systemctl start wazuh-agent

echo "Done. Check the Wazuh dashboard -> Agents to confirm this host shows 'Active'."
