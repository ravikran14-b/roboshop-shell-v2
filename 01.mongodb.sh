#!/bin/bash

source ./common.sh

check_root

timestamp

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y &>> $logs_file
validate $? "installing mongodb"

systemctl enable mongod &>> $logs_file
systemctl start mongod &>> $logs_file
validate $? "enabling and starting mongod service"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf #recheck if the IPs changed to 0.0.0.0 otherwise other servers wont reach out to mongodb
validate $? "Updating remote connections to mongoDB"

systemctl restart mongod
validate $? "restarting mongodb service"

total_time