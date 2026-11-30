#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/shell-practice"
logs_file="${logs_folder}/$0.log"
domain_name=ravi-devops.space
scripts_dir=$( dirname "$(realpath "$0")")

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

nodejs_setup(){
    
    dnf module disable nodejs -y &>> $logs_file
    dnf module enable nodejs:24 -y &>> $logs_file
    dnf install nodejs -y &>> $logs_file
    validate $? "Installing nodejs"

    npm install &>> $logs_file
    validate $? "Installing dependencies"

}

java_setup(){
    dnf module enable maven:3.9 -y &>> $logs_file
    dnf install maven java-25-openjdk-devel -y &>> $logs_file
    validate $? "Installing java and maven"

    # Now we need to select the java version this is manual script= alternatives --config java
    # We have to give= alternatives --set java /usr/lib/jvm/java-25-openjdk/bin/java
    # to check version= java --version

    alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
    validate $? "Setting Java25 as default Java version"

    echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
    source /etc/profile.d/java.sh
    echo $JAVA_HOME
    validate $? "Setting JAVA home under maven"

    mvn clean package &>> $logs_file
    validate $? "Installing dependencies"

    mv target/shipping.jar shipping.jar &>> $logs_file
    validate $? "Moving shipping.jar file"
}

python_setup(){

     dnf install python3.14 python3.14-pip -y  &>> $logs_file
    python3.14 --version  &>> $logs_file
    validate $? "Installing Python"

    python3.14 -m venv /app/.venv &>> $logs_file
    validate $? "Creating virtual environment"

    /app/.venv/bin/pip install -r requirements.txt &>> $logs_file
    validate $? "Installing dependencies"

}
app_setup(){
    id roboshop
    if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    validate $? "Creating system user"

    else
    echo "$(timestamp) [INFO] ==== User already exists... SKIPPING ====" | tee -a $logs_file

    fi

    #adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
    rm -rf /app  &>> $logs_file
    rm -f /tmp/$app_name.zip &>> $logs_file
    validate $? "removing old code if exists"


    mkdir -p /app # -p Prevents errors if the directory already exists (idempotency)
    validate $? "Creating app directory"

    curl -L -o /tmp/$app_name.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/$app_name-v4.zip
    validate $? "Downloadting $app_name"

    cd /app
    unzip /tmp/$app_name.zip
    validate $? "Unzipping"
}

systemd_setup(){

   script_name=$0

        sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/$app_name.service" &>> $logs_file
        cp "$scripts_dir/$app_name.service" "/etc/systemd/system/$app_name.service" &>> $logs_file

        systemctl daemon-reload &>> $logs_file
        systemctl enable $app_name &>> $logs_file
        systemctl start $app_name &>> $logs_file
        validate $? "Starting and enabling $app_name service"
}

restart(){

    systemctl restart $app_name &>> $logs_file
    validate $? "restarting $app_name service"

}

totaltime(){
    echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
    echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file
}