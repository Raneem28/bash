#!/bin/bash

# -------------------------------
# Script: sshconfig.sh
# -------------------------------

USER="devopsuser"
HOME_DIR="/home/$USER"
SSH_DIR="$HOME_DIR/.ssh"
PRIVATE_KEY="$SSH_DIR/id_rsa"
AUTHORIZED_KEYS="$SSH_DIR/authorized_keys"
SSHD_CONFIG="/etc/ssh/sshd_config"
HOST_ALIAS="devopsalias"
HOST_IP="127.0.0.1"

# Ensure root
if [ "$EUID" -ne 0 ]; then
    echo "Run with sudo!"
    exit 1
fi

echo " Step 0: Install SSH if missing"
apt update -y
apt install openssh-server -y

systemctl start ssh
systemctl enable ssh

echo " Step 1: Generate SSH Key Pair"

# Ensure user exists
id "$USER" &>/dev/null || useradd -m $USER

# Create .ssh directory
mkdir -p "$SSH_DIR"
chown -R $USER:$USER "$HOME_DIR"

# Generate SSH key
if [ ! -f "$PRIVATE_KEY" ]; then
    sudo -u $USER ssh-keygen -t rsa -N "" -f "$PRIVATE_KEY"
    echo "[SUCCESS] SSH key generated."
else
    echo "[INFO] SSH key already exists."
fi

# Add public key safely
cat "$PRIVATE_KEY.pub" | sudo tee -a "$AUTHORIZED_KEYS" > /dev/null

# Fix permissions
chown -R $USER:$USER "$SSH_DIR"
chmod 700 "$SSH_DIR"
chmod 600 "$PRIVATE_KEY"
chmod 600 "$AUTHORIZED_KEYS"

echo "[SUCCESS] SSH key setup completed."

echo " Step 2: Disable Password Authentication"

sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD_CONFIG"
sed -i 's/^#\?ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' "$SSHD_CONFIG"

systemctl restart ssh

echo "[SUCCESS] Password authentication disabled."

echo " Step 3: Configure SSH Alias"

sudo -u $USER bash -c "cat > $SSH_DIR/config <<EOF
Host $HOST_ALIAS
    HostName $HOST_IP
    User $USER
    IdentityFile $PRIVATE_KEY
    StrictHostKeyChecking no
EOF"

chmod 600 "$SSH_DIR/config"

echo "[SUCCESS] SSH alias created."

echo " Step 4: Non-Interactive SSH Execution"

sudo -u $USER ssh -o BatchMode=yes $HOST_ALIAS << 'EOF'
mkdir -p ~/test_directory
echo "I am doing the task3." > ~/test_directory/filecreatedinnoninteractivemode.txt
EOF

echo "[SUCCESS] Task completed."
