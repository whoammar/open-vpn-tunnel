#!/bin/bash
set -e

# Log everything
exec > /var/log/user-data.log 2>&1

apt update -y
apt install nginx -y

systemctl enable nginx
systemctl start nginx

echo "<h1>Hello! Welcome to My Private Server</h1>" > /var/www/html/index.html