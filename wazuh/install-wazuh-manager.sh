#!/bin/bash
# Run this ON the Wazuh Azure VM (after SSH-ing into it), not on your laptop.
# Installs the Wazuh all-in-one stack (manager + indexer + dashboard).
# Wazuh doesn't care which cloud it's running on — this script is identical
# to what you'd run on AWS, GCP, or a physical machine.
set -e

echo "== Adding 2GB swap space (Standard_B1s only has 1GB RAM, Wazuh's"
echo "   installer needs more than that to complete without crashing) =="
if [ ! -f /swapfile ]; then
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi
free -h

echo "== Updating system =="
sudo apt-get update -y

echo "== Downloading and running the Wazuh installation assistant =="
curl -sO https://packages.wazuh.com/4.9/wazuh-install.sh
sudo bash ./wazuh-install.sh -a

echo "=================================================================="
echo "Install complete."
echo "Your admin password was printed ABOVE this line — scroll up and"
echo "copy it now (it will NOT be shown again). Username is 'admin'."
echo "Open https://<wazuh_public_ip> in your browser to log in."
echo "=================================================================="
