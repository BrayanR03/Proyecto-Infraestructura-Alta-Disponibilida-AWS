#!/bin/bash

# Actualizar paquetes
dnf update -y

# Instalar Apache
dnf install -y httpd

# Habilitar e iniciar Apache
systemctl enable httpd
systemctl start httpd

# Obtener token para IMDSv2
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
-H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# Obtener el Instance ID
INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" \
http://169.254.169.254/latest/meta-data/instance-id)

# Crear página principal
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
    <title>ASG Demo</title>
</head>
<body style="font-family: Arial; text-align:center; margin-top:50px;">
    <h1>EC2 Auto Scaling Demo</h1>
    <h2>Instancia: $INSTANCE_ID</h2>
    <p>Esta instancia fue creada automáticamente por un Auto Scaling Group.</p>
</body>
</html>
EOF