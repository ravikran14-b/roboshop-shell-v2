#!/bin/bash

app_name=shipping

source ./common.sh

check_root

timestamp



app_setup # appsetup is selected first because to install dependencies after the content is copied to the path

nodejs_setup # installing nodejs and installing dependencies is in this setup


systemd_setup

dnf install mysql -y &>> $logs_file
validate $? "Installing my SQL client"

count=$(mysql -h mysql.ravi-devops.space -u root -pRoboShop@1 -N -B -e "SELECT COUNT(*) AS total_rows FROM cities.cities;")

#Use -z "$var" in an if‑statement to check whether a shell variable is empty
# || - 'or'

if [ -z "$count" ] || [ $count = 0 ]; then

mysql -h mysql.$domain_name -uroot -pRoboShop@1 < /app/db/master-data.sql &>> $logs_file
validate $? "loading shipping data"

else 
    echo -e "$(timestamp) [INFO] Master Data already loaded.... SKIPPING"

fi
# to verify  mysql record count in table
# mysql -h mysql.ravi-ravi-devops.space -u root -pRoboShop@1 -e "SELECT COUNT(*) AS total_rows FROM cities.cities;"

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/app-user.sql
validate $? "Creating app user"

restart


totaltime 