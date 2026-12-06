#!/bin/bash
# User data from the CloudFormation assignment
dnf update -y
dnf install -y git httpd php
systemctl start httpd
systemctl enable httpd
aws s3 cp s3://seis665-public/index.php /var/www/html/ --no-sign-request
systemctl enable --now php-fpm
