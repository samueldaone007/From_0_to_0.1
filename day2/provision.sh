#!/bin/bash

set -euo pipefail

#Add deploy user
if ! id deploy &>/dev/null; then
    sudo useradd -m -s /bin/bash deploy
fi
sudo usermod -aG sudo deploy

#Install nginx and ssh
sudo apt update && sudo apt upgrade -y
sudo apt install nginx openssh-server -y

#Add ssh key
ssh_dir=/home/deploy/.ssh
sudo install -d -m 700 -o deploy -g deploy "$ssh_dir"
echo 'ssh-ed25519 AAAA... you@pc' | sudo tee "$ssh_dir/authorized_keys" >/dev/null
sudo chmod 600 "$ssh_dir/authorized_keys"
sudo chown deploy:deploy "$ssh_dir/authorized_keys"
#Deploy nginx site

echo <html><body>Hello World!</body></html> | sudo tee /var/www/hello.html
sudo tee /etc/nginx/sites-available/mysite >/dev/null <<'EOF'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/mysite;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx
