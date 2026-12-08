variable "aws_region" {
  description = "Região da AWS onde os recursos serão criados."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR da Lab VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR da sub-rede pública."
  type        = string
  default     = "10.0.0.0/24"
}

# ---------- Tarefa 1: valores iniciais ----------
# ---------- Tarefa 4: altere para redimensionar ----------
variable "instance_type" {
  description = "Tipo da instância. Tarefa 1: t3.micro | Tarefa 4: t3.small."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Tamanho do volume raiz em GiB. Tarefa 1: 8 | Tarefa 4: 10."
  type        = number
  default     = 8
}

# ---------- Tarefa 3 ----------
variable "enable_http" {
  description = "Cria a regra de entrada HTTP (porta 80). Tarefa 3: true."
  type        = bool
  default     = true
}

variable "http_allowed_cidr" {
  description = "CIDR com acesso HTTP. 0.0.0.0/0 = IPv4 em qualquer lugar (como no lab)."
  type        = string
  default     = "0.0.0.0/0"
}

# ---------- Tarefa 2 ----------
variable "detailed_monitoring" {
  description = "Monitoramento detalhado (1 minuto). Padrão: básico (5 minutos)."
  type        = bool
  default     = false
}

# ---------- Tarefa 5 ----------
variable "termination_protection" {
  description = "Proteção contra encerramento. Defina false e aplique antes do destroy."
  type        = bool
  default     = true
}
