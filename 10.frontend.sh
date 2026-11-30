#!/bin/bash
app_name=frontend
source ./common.sh

echo "$(timestamp) [INFO] ==== Script started Execution ====" | tee -a $logs_file

dnf module disable nginx -y  &>> $logs_file
dnf module enable nginx:1.26 -y  &>> $logs_file
dnf install nginx -y  &>> $logs_file
validate $? "Installing Nginx"

systemctl enable nginx  &>> $logs_file
systemctl start nginx   &>> $logs_file
validate $? "Starting Nginx Service"

#adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
rm -rf /usr/share/nginx/html/* &>> $logs_file
validate $? "removing default html file"


curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip
cd /usr/share/nginx/html
unzip /tmp/frontend.zip
validate $? "Downloadting frontend content"


script_name=$0

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/roboshop.conf" &>> $logs_file
cp "$scripts_dir/roboshop.conf" /etc/nginx/default.d/roboshop.conf &>> $logs_file
validate $? "Copied roboshop config"


nginx -t   &>> $logs_file
validate $? "Nginx syntax"

systemctl restart nginx  &>> $logs_file
systemctl status nginx  
validate $? "restarting nginx service"

curl http://localhost/health
curl http://localhost/api/catalogue/health
validate $? "health check"

totaltime