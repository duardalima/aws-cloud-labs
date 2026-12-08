############################
# AMI: Amazon Linux 2023
############################
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

############################
# Rede: Lab VPC
############################
resource "aws_vpc" "lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "Lab VPC" }
}

resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id

  tags = { Name = "Lab IGW" }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = { Name = "Public Subnet 1" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }

  tags = { Name = "Public Route Table" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

############################
# Security Group
# Sem regras SSH (o lab não faz login na instância).
############################
resource "aws_security_group" "web" {
  name        = "Web Server security group"
  description = "Security group for my web server"
  vpc_id      = aws_vpc.lab.id

  tags = { Name = "Web Server security group" }
}

# Tarefa 3: libera HTTP (porta 80)
resource "aws_vpc_security_group_ingress_rule" "http" {
  count = var.enable_http ? 1 : 0

  security_group_id = aws_security_group.web.id
  description       = "HTTP"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.http_allowed_cidr
}

# Saída liberada (necessária para o yum instalar o httpd)
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.web.id
  description       = "Todo o trafego de saida"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

############################
# Instância EC2: Web Server
############################
resource "aws_instance" "web" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type # Tarefa 4: alterar para t3.small
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  # Sem par de chaves (key_name omitido)

  monitoring              = var.detailed_monitoring
  disable_api_termination = var.termination_protection

  root_block_device {
    volume_size           = var.root_volume_size # Tarefa 4: alterar para 10
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data = <<-EOF
    #!/bin/bash
    yum -y install httpd
    systemctl enable httpd
    systemctl start httpd
    echo '<html><h1>Hello From Your Web Server!</h1></html>' > /var/www/html/index.html
  EOF

  tags = { Name = "Web Server" }
}