output "vpc_id" {
  description = "ID da VPC"
  value       = aws_vpc.lab.id
}

output "public_subnet_ids" {
  description = "IDs das sub-redes públicas"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs das sub-redes privadas"
  value       = aws_subnet.private[*].id
}

output "web_server_public_ip" {
  description = "IP público do servidor web"
  value       = aws_instance.web.public_ip
}

output "web_server_public_dns" {
  description = "DNS público do servidor web"
  value       = aws_instance.web.public_dns
}

output "web_server_url" {
  description = "URL para acessar o servidor web"
  value       = "http://${aws_instance.web.public_dns}"
}
