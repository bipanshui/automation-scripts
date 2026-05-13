#!/bin/bash
set -e 

echo "updating system packages..."
sudo apt update -y  

echo "installing java"
sudo apt install -y openjdk-21-jdk
echo "Installing required packages..."
sudo apt install -y curl gnupg ca-certificates

echo "Creating keyrings directory..."
sudo mkdir -p /etc/apt/keyrings

echo "Downloading Jenkins GPG key..."
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | \
sudo gpg --dearmor -o /etc/apt/keyrings/jenkins.gpg

echo "Adding Jenkins repository..."
echo "deb [signed-by=/etc/apt/keyrings/jenkins.gpg] https://pkg.jenkins.io/debian-stable binary/" | \
sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

echo "Updating packages..."
sudo apt update

echo "Installing jenkins"
sudo apt install -y jenkins

echo "Installing nginx"
sudo apt install -y nginx

echo "Starting and enabling jenkins"
sudo systemctl enable jenkins
sudo systemctl start jenkins

echo "Starting and enabling nginx"
sudo systemctl enable nginx
sudo systemctl start nginx

echo "Creating nginx reverse proxy config"

sudo tee /etc/nginx/sites-available/jenkins > /dev/null <<EOF
   server{
        listen 80;
        server_name _;

        location / {
            proxy_pass http://localhost:8080;

            proxy_set_header HOST \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;

            proxy_http_version 1.1;
            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";
        }
   }
EOF

echo "Removing default nginx site"
sudo rm -rf /etc/nginx/sites-available/default

echo "Enabling nginx config"
sudo ln -sf /etc/nginx/sites-available/jenkins /etc/nginx/sites-enables/jenkins

echo "Testing nginx"
sudo nginx -t 

echo "Reloading nginx"
sudo systemctl reload nginx 

echo "Done!"
echo ""
echo "Access Jenkins at:"
echo "http://$(curl -s ifconfig.me)"
echo ""
echo "Initial Jenkins admin password:"
echo ""
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
