output "s3_bucket_name" {
  description = "Nome do bucket (S3-BUCKET-NAME nos comandos do lab)."
  value       = aws_s3_bucket.images.bucket
}

output "command_host_instance_id" {
  value = aws_instance.command_host.id
}

output "command_host_public_ip" {
  value = aws_instance.command_host.public_ip
}

output "processor_instance_id" {
  description = "INSTANCE-ID do Processor."
  value       = aws_instance.processor.id
}

output "processor_public_ip" {
  value = aws_instance.processor.public_ip
}

output "processor_volume_id" {
  description = "VOLUME-ID do volume raiz do Processor."
  value       = aws_instance.processor.root_block_device[0].volume_id
}

output "connect_command_host" {
  description = "Conectar ao Command Host via EC2 Instance Connect (AWS CLI v2)."
  value       = "aws ec2-instance-connect ssh --instance-id ${aws_instance.command_host.id} --region ${var.region}"
}

output "connect_processor" {
  description = "Conectar ao Processor via EC2 Instance Connect (AWS CLI v2)."
  value       = "aws ec2-instance-connect ssh --instance-id ${aws_instance.processor.id} --region ${var.region}"
}
