#!/bin/bash
set -euxo pipefail

dnf install -y unzip wget cronie python3-boto3
systemctl enable --now crond

# Região padrão para a AWS CLI / boto3 do usuário ec2-user
install -d -o ec2-user -g ec2-user /home/ec2-user/.aws
cat > /home/ec2-user/.aws/config <<CFG
[default]
region = ${region}
CFG
chown ec2-user:ec2-user /home/ec2-user/.aws/config

# Variáveis úteis para os comandos do lab
cat > /etc/profile.d/lab.sh <<ENV
export AWS_DEFAULT_REGION=${region}
export S3_BUCKET_NAME=${bucket_name}
ENV

%{ if install_snapshotter ~}
cat > /home/ec2-user/snapshotter_v2.py <<'PYEOF'
${snapshotter_py}
PYEOF
chown ec2-user:ec2-user /home/ec2-user/snapshotter_v2.py
%{ endif ~}
