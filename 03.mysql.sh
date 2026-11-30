#!/bin/bash

source ./common.sh

check_root

timestamp

dnf module enable mysql:8.4 -y &>> $logs_file
dnf install mysql-server -y &>> $logs_file
validate $? "Installing mysql"

systemctl enable mysqld &>> $logs_file
systemctl start mysqld &>> $logs_file
validate $? "Starting MySQL services"

mysql_secure_installation --set-root-pass RoboShop@1 &>> $logs_file #during initial setup to create a dedicated application user with limited permissions (for example, access to only one database) and restrict root to localhost logins only.
validate $? "Setup MySQL root password"

total_time