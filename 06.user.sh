#!/bin/bash

app_name=user

source ./common.sh

check_root

timestamp



app_setup # appsetup is selected first because to install dependencies after the content is copied to the path

nodejs_setup # installing nodejs and installing dependencies is in this setup


systemd_setup

restart


totaltime 