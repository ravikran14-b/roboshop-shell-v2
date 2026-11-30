#!/bin/bash

source ./common.sh

check_root

timestamp


cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo &>> $logs_file
validate $? "copying rebbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "installing rabbitmq"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file
validate $? "installing rabbitmq service"

# idempotency - script should verify if the user already exists or not if not  proceed creating new one

rabbitmqctl list_users | grep -qw "roboshop"
if [ $? -ne 0 ]; then

rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
validate $? "Creating RabbitMQ user for Roboshop"
 
 else 
 echo "$(timestamp) [INFO] ==== User already exists...SKIPPING ====" | tee -a $logs_file


 fi

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file
validate $? "Setting permissions for rabbitMQ"

totaltime