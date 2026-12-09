#!/bin/bash

# Instala o Apache Web Server e o PHP
yum install -y httpd mysql php

# Baixa os arquivos do laboratório
wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-100-RESTRT-1/267-lab-NF-build-vpc-web-server/s3/lab-app.zip
unzip lab-app.zip -d /var/www/html/

# Ativa o servidor web
chkconfig httpd on
service httpd start
