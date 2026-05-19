#!/bin/bash

# File paths

FILE="system_health.html"          # Output HTML file
NGINX="/var/www/html"              # Default nginx root directory

# Step 1: Get Current Date
DATE=$(date +"%A, %b %Y")

# Step 2: Get CPU Usage
# top -bn1 → runs top once in batch mode
# awk extracts idle CPU ($8) and subtracts from 100
CPU=$(top -bn1 | awk '/Cpu/ {printf "%.2f%%", 100-$8}')

# Step 3: Get Memory Usage
# free -m gives memory in MB
# Convert total to GB and calculate percentages
read MT MU MA <<< $(free -m | awk 'NR==2 {
    printf "%d %.2f%% %.2f%%", $2/1024, $3/$2*100, $7/$2*100
}')

# Step 4: Get Swap Memory
# NR==3 → "Swap" row
# Handle case when swap = 0 to avoid division errors
read ST SU SA <<< $(free -m | awk 'NR==3 {
    printf "%dMb %.2f%% %.2f%%",
    $2,
    ($2>0 ? $3/$2*100 : 0),
    ($2>0 ? ($2-$3)/$2*100 : 0)
}')

# Step 5: Get Disk Usage (Total)
# df -h → human readable format
# --exclude-type=tmpfs → exclude tmpfs as required
read DT DU DA <<< $(df -h --total --exclude-type=tmpfs | tail -1 | awk '{print $2,$5,$4}')

# Step 6: Get Disk Partitions
# awk filters:
# !/^Filesystem/ → remove header
# Builds HTML table rows dynamically
PART=$(df -h --exclude-type=tmpfs | awk '!/^Filesystem/ {
    print "<tr><td>"$1"</td><td>"$5"</td><td>"$4"</td></tr>"
}')

# Step 7: Generate HTML (HEREDOC)
# cat <<EOF writes everything into the HTML file
# Variables like $DATE are automatically inserted
cat <<EOF > $FILE
<html>
<head>
    <title>System Health Report</title>
</head>
<body>

<h1>System Health Report</h1>
<p>Generated on: <b>$DATE</b></p>

<h3>CPU Usage</h3>
<p>$CPU</p>

<h3>Memory Usage</h3>
<table border="1">
<tr><th>Total</th><th>Used</th><th>Available</th></tr>
<tr><td>${MT}Gb</td><td>$MU</td><td>$MA</td></tr>
</table>

<h3>Swap Memory</h3>
<table border="1">
<tr><th>Total</th><th>Used</th><th>Available</th></tr>
<tr><td>$ST</td><td>$SU</td><td>$SA</td></tr>
</table>

<h3>Disk Usage</h3>
<table border="1">
<tr><th>Total</th><th>Used</th><th>Available</th></tr>
<tr><td>$DT</td><td>$DU</td><td>$DA</td></tr>
</table>

<h3>Disk Partitions</h3>
<table border="1">
<tr><th>Disk</th><th>Used</th><th>Available</th></tr>
$PART
</table>

</body>
</html>
EOF

echo "HTML report generated: $FILE"

# Step 8: Install & Start Nginx
# -------------------------------
sudo apt install -y nginx > /dev/null

# Copy HTML file as index.html
sudo cp $FILE $NGINX/index.html

# Restart nginx to apply changes
sudo systemctl restart nginx

# Step 9: Verify Server Status
# Check if nginx is running
if systemctl is-active --quiet nginx; then
    echo "SUCCESS: Report hosted at http://localhost"
else
    echo "ERROR: nginx failed to start"
    exit 1
fi
