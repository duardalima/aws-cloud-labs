# AWS VPC + Servidor Web (Terraform)

Laboratório prático em que uma **VPC personalizada** é criada na AWS e um **servidor web Apache/PHP** é iniciado em uma instância EC2. Toda a infraestrutura é provisionada com **Terraform** (Infraestrutura como Código).

## Arquitetura

| Recurso | Detalhes |
|---|---|
| VPC | `Lab VPC` — `10.0.0.0/16` |
| Sub-redes públicas | `Public Subnet 1` (`10.0.0.0/24`) e `Public Subnet 2` (`10.0.2.0/24`) |
| Sub-redes privadas | `Private Subnet 1` (`10.0.1.0/24`) e `Private Subnet 2` (`10.0.3.0/24`) |
| Zonas de disponibilidade | 2 (sub-redes 1 na AZ "a" e sub-redes 2 na AZ "b") |
| Internet Gateway | Rota `0.0.0.0/0` da tabela de rotas pública |
| NAT Gateway | 1 NAT na `Public Subnet 1`, usado pela tabela de rotas privada |
| Security Group | `Web Security Group` — HTTP (80) liberado para `0.0.0.0/0` |
| EC2 | `Web Server 1` — Amazon Linux 2, `t3.micro`, na `Public Subnet 2` (AZ B) |

![Diagrama da arquitetura](architecture.png)

## Estrutura do projeto

```
.
├── versions.tf     # Versões do Terraform e do provider AWS
├── variables.tf    # Variáveis de entrada
├── main.tf         # Recursos (VPC, subnets, rotas, SG, EC2)
├── user_data.sh    # Script que instala e inicia o Apache + PHP
├── outputs.tf      # Saídas (IP, DNS e URL do servidor)
├── architecture.png # Diagrama da arquitetura
└── .gitignore
```

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- Credenciais da AWS configuradas (`aws configure` ou variáveis de ambiente)
- Um par de chaves EC2 existente na região (padrão: `vockey`, do AWS Academy Learner Lab)

## Como usar

```bash
terraform init
terraform plan
terraform apply
```

Ao final, acesse a URL exibida em `web_server_url`. Aguarde 1 a 2 minutos após o `apply` para o Apache terminar de iniciar.

Para usar outra região ou outro par de chaves:

```bash
terraform apply -var="aws_region=us-east-1" -var="key_name=minha-chave"
```

## Limpeza

O NAT Gateway gera custo por hora. Quando terminar, destrua tudo:

```bash
terraform destroy
```

## Conceitos praticados

- Criação de VPC, sub-redes públicas e privadas
- Internet Gateway, NAT Gateway e tabelas de rotas
- Security Groups
- EC2 com `user_data`
- Infraestrutura como Código com Terraform
