variable "region" {
  description = "Região AWS onde o laboratório será criado."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo usado nos nomes dos recursos."
  type        = string
  default     = "managing-storage-lab"
}

variable "vpc_cidr" {
  description = "CIDR da VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR da sub-rede pública."
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "Tipo das instâncias EC2 (Command Host e Processor)."
  type        = string
  default     = "t3.micro"
}

variable "enable_s3_versioning" {
  description = "Ativa o versionamento no bucket. No lab original isso é feito manualmente na Tarefa 3.2 (aws s3api put-bucket-versioning); deixe false para repetir esse passo."
  type        = bool
  default     = false
}

variable "extra_ssh_cidrs" {
  description = "CIDRs adicionais com acesso SSH (porta 22), caso queira usar um cliente SSH além do EC2 Instance Connect."
  type        = list(string)
  default     = []
}
