output "instance_id" {
  description = "ID da instância EC2."
  value       = aws_instance.web.id
}

output "instance_type" {
  description = "Tipo atual da instância."
  value       = aws_instance.web.instance_type
}

output "public_ip" {
  description = "Endereço IPv4 público."
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Nome DNS público."
  value       = aws_instance.web.public_dns
}

output "web_url" {
  description = "URL do servidor web."
  value       = "http://${aws_instance.web.public_ip}"
}