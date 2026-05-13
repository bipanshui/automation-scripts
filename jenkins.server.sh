#!/bin/bash
set -e 

echo "updating system packages..."
sudo apt update -y  

echo "installing java"
sudo apt install -y fontconfig openjdk-21-jre

java -version

# Remove any stale Jenkins repo/key material before re-adding the current key.
sudo rm -f /etc/apt/sources.list.d/jenkins.list
sudo rm -f /etc/apt/keyrings/jenkins-keyring.asc
sudo rm -f /usr/share/keyrings/jenkins-keyring.asc

sudo install -d -m 0755 /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update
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
sudo ln -sf /etc/nginx/sites-available/jenkins /etc/nginx/sites-enabled/jenkins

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
