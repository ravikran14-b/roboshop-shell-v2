#!/bin/bash

app_name=shipping

source ./common.sh

check_root

timestamp



app_setup # appsetup is selected first because to install dependencies after the content is copied to the path

python_setup 


systemd_setup

restart


totaltime 