#!/bin/bash

set -e

echo "Stopping services..."

sudo systemctl stop jenkins || true
sudo systemctl stop nginx || true

echo "Disabling services..."

sudo systemctl disable jenkins || true
sudo systemctl disable nginx || true

echo "Removing Jenkins and Nginx packages..."

sudo apt purge -y jenkins nginx fontconfig openjdk-21-jre

echo "Removing unused dependencies..."

sudo apt autoremove -y

echo "Removing Jenkins repository and key..."

sudo rm -f /etc/apt/sources.list.d/jenkins.list
sudo rm -f /etc/apt/keyrings/jenkins-keyring.asc
sudo rm -f /usr/share/keyrings/jenkins-keyring.asc

echo "Removing Jenkins data and configs..."

sudo rm -rf /var/lib/jenkins
sudo rm -rf /etc/jenkins
sudo rm -rf /var/log/jenkins
sudo rm -rf /var/cache/jenkins

echo "Removing Nginx configs..."

sudo rm -f /etc/nginx/sites-available/jenkins
sudo rm -f /etc/nginx/sites-enabled/jenkins

echo "Removing Nginx directories..."

sudo rm -rf /etc/nginx

echo "Removing firewall rules..."

sudo ufw delete allow 80/tcp || true
sudo ufw delete allow 8080/tcp || true

echo "Reloading systemd..."

sudo systemctl daemon-reload

echo "Updating package list..."

sudo apt update -y

echo ""
echo "Cleanup completed successfully."
