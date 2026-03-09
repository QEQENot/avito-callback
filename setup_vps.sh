#!/bin/bash
# === VPS Setup Script for KonkurentAuto Bot ===

set -e

echo "=== 1. SSH Key ==="
mkdir -p ~/.ssh
echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE5pZdpygL+Nzn6TCLsX9YIZ1gbBi9rP+8zmkgXwzC2c Mercedes@HOME-PC" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
echo "SSH key added"

echo "=== 2. System Update ==="
apt update && apt upgrade -y

echo "=== 3. Install Packages ==="
apt install -y python3 python3-pip python3-venv nginx certbot python3-certbot-nginx git

echo "=== 4. Create Bot Directory ==="
mkdir -p /opt/bot
cd /opt/bot
python3 -m venv venv
source venv/bin/activate
pip install requests beautifulsoup4 openpyxl python-telegram-bot aiohttp httpx

echo "=== 5. Configure Nginx ==="
cat > /etc/nginx/sites-available/goodmanrus.ru << 'NGINX'
server {
    listen 80;
    server_name goodmanrus.ru www.goodmanrus.ru;

    location /callback {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location / {
        return 200 'OK';
        add_header Content-Type text/plain;
    }
}
NGINX

ln -sf /etc/nginx/sites-available/goodmanrus.ru /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx

echo "=== 6. SSL Certificate ==="
certbot --nginx -d goodmanrus.ru --non-interactive --agree-tos -m admin@goodmanrus.ru || echo "SSL will be configured after DNS propagation"

echo "=== 7. Firewall ==="
ufw allow 22
ufw allow 80
ufw allow 443
ufw --force enable

echo ""
echo "========================================="
echo "  DONE! Server is ready."
echo "  Now waiting for bot files via SCP..."
echo "========================================="
