#!/bin/bash
dnf update -y
dnf install -y nginx
systemctl enable --now nginx

# IMDSv2 : jeton, puis métadonnées de l'instance
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

echo "<h1>Terraform Cloud Project</h1><p>Host: $(hostname)</p><p>Instance: $INSTANCE_ID</p><p>Zone: $AZ</p>" > /usr/share/nginx/html/index.html