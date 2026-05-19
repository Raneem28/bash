#!/bin/bash

# -------------------------------
# Script: filedir.sh
# Purpose: File & directory setup
# -------------------------------

# Create directory
sudo mkdir -p /devopsdir

# Create file and write content
echo "AoA, Hello DevOps!" | sudo tee /devopsdir/devopsfile.txt

# Change ownership
sudo chown devopsuser:devopsgroup /devopsdir/devopsfile.txt
sudo chown devopsuser:devopsgroup /devopsdir

# Permissions
sudo chmod 766 /devopsdir        # rwx for user, rw for others
sudo chmod 664 /devopsdir/devopsfile.txt  # rw for user, r for others

echo "Directory and file configured."
