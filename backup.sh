#!/bin/bash

SRC="/devopsdir"
DEST="/home/devopsuser/backup"

# Create backup directory
mkdir -p $DEST

# Timestamp
# Date format ensures each backup has a unique name
TIME=$(date +"%Y%m%d_%H%M%S")

# Create backup
# -c = create archive
# -z = gzip compression
# -f = filename
tar -czf $DEST/devops_backup_$TIME.tar.gz $SRC

echo "Backup created: devops_backup_$TIME.tar.gz"

# setup cron (every 10 minutes)
# This adds a cron job that runs this script every 10 minutes
# */10 * * * * = every 10 minutes
# realpath gives full path of script (important for cron)
SCRIPT_PATH=$(realpath $0)

# Add cron job (avoids error if crontab is empty)
(crontab -l 2>/dev/null; echo "*/10 * * * * $SCRIPT_PATH") | crontab -

echo "Cron job set: backup runs every 10 minutes"
