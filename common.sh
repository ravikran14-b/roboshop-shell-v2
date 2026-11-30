#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/shell-practice"
logs_file="${logs_folder}/$0.log"

check_root(){
if [ $user_id -ne 0 ]; then
     echo "Please run the script with sudo accesss"
     exit 1
fi
}


mkdir -p $logs_folder

timestamp() {
    date +"%F %T"
}


mkdir -p $logs_folder

echo "$(timestamp) [INFO] ==== Script started Execution ====" | tee -a $logs_file

validate(){
    if [ $1 -ne 0 ]; then
       echo "$2....FAILED" | tee -a $logs_file
       exit 1
    else 
   echo "$2... SUCCESS" | tee -a $logs_file
fi
}

total_time(){
    echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
    echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file
}