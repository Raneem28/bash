#!/bin/bash

# Part 1: Variables and Logging
REG="2023597"
LOG_FILE="lamp-setup-$REG.log"

# Function to log messages with timestamp
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a $LOG_FILE
}

# Part 2: Command Line Arguments
ACTION=""
WEBSERVER="Apache"   # Default

while [ $# -gt 0 ]; do
    case "$1" in
        -i)
            ACTION="install"
            ;;
        -d)
            ACTION="delete"
            ;;
        -ws)
            WEBSERVER="$2"
            shift
            ;;
        *)
            echo "Usage: $0 -i|-d [-ws Apache|Nginx]"
            exit 1
            ;;
    esac
    shift
done

# Check if action is provided
if [ -z "$ACTION" ]; then
    echo "Error: Please use -i (install) or -d (delete)"
    exit 1
fi

log "Script started | Action: $ACTION | WebServer: $WEBSERVER"

# Part 3: Install Web Server

install_webserver() {

    log "Checking existing web servers..."

    # If Apache exists
    if dpkg -l | grep -q apache2; then
        echo "Apache already installed."
        read -p "Remove it? (Y/n): " choice
        if [[ "$choice" =~ ^[Yy]$ ]]; then
            log "Removing Apache"
            sudo apt remove --purge -y apache2 > /dev/null
        fi
    fi

    # If Nginx exists
    if dpkg -l | grep -q nginx; then
        echo "Nginx already installed."
        read -p "Remove it? (Y/n): " choice
        if [[ "$choice" =~ ^[Yy]$ ]]; then
            log "Removing Nginx"
            sudo apt remove --purge -y nginx > /dev/null
        fi
    fi

    # Install selected server
    sudo apt update -y > /dev/null

    if [ "$WEBSERVER" = "Apache" ]; then
        log "Installing Apache"
        sudo apt install -y apache2 > /dev/null
        sudo systemctl start apache2
        sudo systemctl enable apache2

    elif [ "$WEBSERVER" = "Nginx" ]; then
        log "Installing Nginx"
        sudo apt install -y nginx > /dev/null
        sudo systemctl start nginx
        sudo systemctl enable nginx
    else
        log "Error: Invalid web server"
        exit 1
    fi

    log "$WEBSERVER installed successfully"
}

# Part 4: Install PHP

install_php() {

    if command -v php &>/dev/null; then
        log "PHP already installed"
        return
    fi

    log "Installing PHP and modules"

    sudo apt install -y php php-mysql php-cli php-common php-curl php-xml php-mbstring > /dev/null

    # Apache uses module, Nginx uses php-fpm
    if [ "$WEBSERVER" = "Apache" ]; then
        sudo apt install -y libapache2-mod-php > /dev/null
    else
        sudo apt install -y php-fpm > /dev/null
    fi

    log "PHP installed successfully"
}

# Part 5: Install MySQL

install_mysql() {

    if command -v mysql &>/dev/null; then
        log "MySQL already installed"
        return
    fi

    log "Installing MySQL"

    # Generate random password
    MYSQL_PASS=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12)

    # Set password for non-interactive install
    sudo debconf-set-selections <<< "mysql-server mysql-server/root_password password $MYSQL_PASS"
    sudo debconf-set-selections <<< "mysql-server mysql-server/root_password_again password $MYSQL_PASS"

    sudo apt install -y mysql-server > /dev/null

    sudo systemctl start mysql
    sudo systemctl enable mysql

    log "MySQL installed"
    log "MySQL Root Password: $MYSQL_PASS"

    echo "MySQL Root Password: $MYSQL_PASS"
}

# Part 6: Delete LAMP Stack

delete_lamp() {

    echo "WARNING: This will delete all LAMP services"
    read -p "Are you sure? (Y/n): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then

        log "Deletion cancelled"
        exit 0
    fi

    log "Deleting LAMP stack"

    sudo apt remove --purge -y apache2 nginx php* mysql-server mysql-client mysql-common > /dev/null
    sudo rm -rf /var/lib/mysql
    sudo apt autoremove -y > /dev/null

    log "LAMP stack removed successfully"
}

# Part 7: Main Execution

if [ "$ACTION" = "install" ]; then
    install_webserver
    install_php
    install_mysql
    log "Installation completed"

elif [ "$ACTION" = "delete" ]; then
    delete_lamp
fi

log "Script finished"
