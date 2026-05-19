#!/bin/bash

# Create group
sudo groupadd devopsgroup

# Create user
sudo useradd -m devopsuser

# Add user to group
sudo usermod -aG devopsgroup devopsuser

echo "User and group created successfully."
