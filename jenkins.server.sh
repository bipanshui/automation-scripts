#!/bin/bash
set -e 

echo "updating system packages..."
sudo apt update -y  

echo "installing java"
sudo apt install -y openjdk-21-jdk

echo "Installing required packages..."
sudo apt install -y curl gnupg2 ca-certificates lsb-release ubuntu-keyring

echo "Adding Jenkins repository..."
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | \
sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo "Adding Jenkins apt source..."
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
https://pkg.jenkins.io/debian-stable binary/ | \
sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null




