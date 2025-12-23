#!/bin/bash
# Update system packages
apt-get update

# Install Apache web server
apt-get install -y apache2

# Get the hostname
HOSTNAME=$(hostname)

# Create custom index.html with hostname
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>OpenStack Instance</title>
</head>
<body>
    <h1>Welcome to $HOSTNAME</h1>
    <p>This page is served from: $HOSTNAME</p>
</body>
</html>
EOF

# Ensure Apache is running
systemctl start apache2
systemctl enable apache2