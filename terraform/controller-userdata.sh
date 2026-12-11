#!/bin/bash
set -eux

apt-get update
apt-get install -y python3-venv git curl

# Ansible with the AWS SDK in its own virtual environment
python3 -m venv /opt/ansible
/opt/ansible/bin/pip install ansible boto3 botocore
ln -sf /opt/ansible/bin/ansible* /usr/local/bin/

# Session Manager plugin, required by the aws_ssm connection
curl -fsSL -o /tmp/session-manager-plugin.deb \
  https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_64bit/session-manager-plugin.deb
dpkg -i /tmp/session-manager-plugin.deb

# Collections shared by every user on the controller
/opt/ansible/bin/ansible-galaxy collection install amazon.aws community.aws \
  -p /usr/share/ansible/collections
