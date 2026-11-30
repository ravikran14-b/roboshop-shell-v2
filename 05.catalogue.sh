#!/bin/bash

app_name=catalogue

source ./common.sh

check_root

timestamp


nodejs_setup

app_setup # appsetup is selected first because to install dependencies after the content is copied to the path

nodejs_setup # installing nodejs and installing dependencies is in this setup


systemd_setup




cp "$scripts_dir/mongo.repo" /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "Adding Mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "installing mongodb client"

Product_count=$(mongosh --host mongodb.$domain_name --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()')
validate $? "Connecting to Mongodb"

if [ $product_count = 0 ]; then

mongosh --host "mongodb.$domain_name" </app/db/master-data.js
validate $? "loading products"

else

echo "$(timestamp) [INFO] ==== Products are already loaded.. SKIPPING ====" | tee -a $logs_file

fi

restart


totaltime 