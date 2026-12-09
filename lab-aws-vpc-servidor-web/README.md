# Arquitetura de Rede Customizada na AWS (VPC + EC2 Web Server)

Implementação de uma infraestrutura de rede isolada e escalável na AWS utilizando Amazon VPC, com segmentação de sub-redes públicas e privadas em múltiplas Zonas de Disponibilidade, roteamento via Internet Gateway e NAT Gateway, e deploy de um servidor web em Amazon EC2.

## Objetivos do Laboratório
* Provisionar uma Virtual Private Cloud (VPC) customizada (`10.0.0.0/16`).
* Estruturar sub-redes públicas e privadas para isolamento de camadas de aplicação.
* Configurar tabelas de rotas e gateways de acesso à internet (IGW e NAT Gateway).
* Aplicar regras de firewall em nível de instância com Security Groups.
* Implantar e validar um servidor web em uma instância Amazon EC2.

## Arquitetura da Solução
Neste laboratório, utilizei a Amazon Virtual Private Cloud (VPC) para criar minha própria VPC e adicionar componentes adicionais a ela para produzir uma rede personalizada para um cliente Fortune 100. Eu também realizei a criação de grupos de segurança para a instancia EC2. Em seguida, consigurei e personalizei uma instancia do EC2 para executar um servidor web e iniciá-lo na VPC que parece com o seguinte diagrama do cliente:

![Ícone](architecture.png)

## Passo a Passo da Implementação 

### Task 1: Criação da VPC 

1. No canto superior direito, escolha **AWS** para abrir o Console de Gerenciamento da AWS.
2. Na barra de pesquisa, digite **VPC** e selecione **VPC** na lista.
3. No painel da Amazon VPC, escolha **Criar VPC** e configure:
   - **Recursos a serem criados:** VPC e muito mais
   - **Geração automática da etiqueta de nome:** desmarque
   - **IPv4 CIDR:** `10.0.0.0/16`
   - **IPv6 CIDR block:** Nenhum bloco CIDR IPv6
   - **Tenancy:** Padrão
   - **Número de Zonas de Disponibilidade:** 1
   - **Sub-redes públicas:** 1
   - **Sub-redes privadas:** 1
4. Expanda **Personalizar blocos CIDR de sub-redes** e defina:
   - **Sub-rede pública (us-west-2a):** `10.0.0.0/24`
   - **Sub-rede privada (us-west-2a):** `10.0.1.0/24`
5. Defina **Gateways NAT:** Em 1 AZ
6. Defina **Endpoints da VPC:** Nenhum
7. No painel **Visualização**, nomeie os recursos:
   - **VPC:** Lab VPC
   - **Sub-redes:** Public Subnet 1 e Private Subnet 1
   - **Tabelas de rota:** Public Route Table e Private Route Table
8. Escolha **Criar VPC**.
9. Na tela de sucesso, selecione **Visualizar VPC** para conferir os detalhes da Lab VPC

| Recurso | Nome / Configuração | Detalhes / CIDR |
| :--- | :--- | :--- |
| **VPC** | `Lab VPC` | `10.0.0.0/16` (Tenancy Padrão) |
| **Sub-rede Pública 1** | `Public Subnet 1` | `10.0.0.0/24` (us-west-2a) |
| **Sub-rede Privada 1** | `Private Subnet 1` | `10.0.1.0/24` (us-west-2a) |
| **NAT Gateway** | `NAT Gateway em 1 AZ` | Alocado na `Public Subnet 1` |
| **Tabelas de Rotas** | `Public Route Table` / `Private Route Table` | Associadas às respectivas sub-redes |

---
### Task 2: Criar sub-redes adicionais

1. No painel de navegação à esquerda, escolha **Sub-redes**.
2. Para configurar a segunda sub-rede pública, escolha **Criar sub-rede** e defina:
   - **VPC ID:** Lab VPC
   - **Nome da sub-rede:** `Public Subnet 2`
   - **Zona de disponibilidade:** Sem preferências
   - **IPv4 CIDR block:** `10.0.2.0/24`
3. Selecione **Criar sub-rede**. (A sub-rede terá todos os endereços IP que começam com `10.0.2.x`.)
4. Para configurar a segunda sub-rede privada, escolha **Criar sub-rede** e defina:
   - **VPC ID:** Lab VPC
   - **Nome da sub-rede:** `Private Subnet 2`
   - **Zona de disponibilidade:** Sem preferências
   - **IPv4 CIDR block:** `10.0.3.0/24`
5. Selecione **Criar sub-rede**. (A sub-rede terá todos os endereços IP que começam com `10.0.3.x`.)

| Recurso | Nome / Configuração | Detalhes / CIDR |
| :--- | :--- | :--- |
| **Sub-rede Pública 2** | `Public Subnet 2` | `10.0.2.0/24` (AZ: Sem preferências) |
| **Sub-rede Privada 2** | `Private Subnet 2` | `10.0.3.0/24` (AZ: Sem preferências) |

---
### Task 3: Associar as sub-redes e adicione rotas.

**Tabela de Rotas Pública:**
1. No painel de navegação à esquerda, escolha **Tabelas de rotas**.
2. Selecione **Tabela de rotas públicas**.
3. No painel inferior, escolha a guia **Associações de sub-rede**.
4. Em **Sub-redes sem associações explícitas**, escolha **Editar associações de sub-rede**.
5. Marque a caixa de seleção para `Public Subnet 2`.
6. Selecione **Salvar associações**.

**Tabela de Rotas Privada:**
1. Selecione **Tabela de rotas privadas**.
2. No painel inferior, escolha a guia **Associações de sub-rede**.
3. Em **Sub-redes sem associações explícitas**, escolha **Editar associações de sub-rede**.
4. Marque a caixa de seleção para `Private Subnet 2`.
5. Selecione **Salvar associações**.

| Tabela de Rotas | Sub-rede a ser associada | Ação no Console |
| :--- | :--- | :--- |
| **Tabela de rotas públicas** | `Public Subnet 2` | Editar associações > Marcar `Public Subnet 2` > Salvar |
| **Tabela de rotas privadas** | `Private Subnet 2` | Editar associações > Marcar `Private Subnet 2` > Salvar |

### Task 4: Criar um Grupo de Segurança

1. No painel de navegação à esquerda, escolha **Grupos de segurança**.
2. Selecione **Criar grupo de segurança**.
3. Configure o grupo de segurança com as seguintes opções:
   - **Nome do grupo de segurança:** `Web Security Group`
   - **Descrição:** `Enable HTTP access`
   - **VPC:** `Lab VPC`
4. Em **Regras de entrada**, selecione **Adicionar regra** e configure:
   - **Tipo:** HTTP
   - **Origem:** Anywhere-IPv4
   - **Descrição:** `Permit web requests`
5. Selecione **Criar grupo de segurança**.

| Recurso | Nome / Configuração | Detalhes / Regras |
| :--- | :--- | :--- |
| **Grupo de Segurança** | `Web Security Group` | VPC: `Lab VPC` \| Descrição: `Enable HTTP access` |
| **Regra de Entrada** | HTTP | Origem: `0.0.0.0/0` (Anywhere-IPv4) |

### Task 5: Iniciar uma instância de servidor web

1. No Console de Gerenciamento da AWS, na barra de pesquisa, digite **EC2** e selecione-o para acessar o Console de Gerenciamento do EC2.
2. No painel de navegação à esquerda, selecione **Instâncias**.
3. Escolha **Executar instâncias** e configure:
   - **Nome e tags:** `Web Server 1`
   - **Application and OS Images (AMI):**
     - **Início rápido:** Amazon Linux
     - **AMI:** `Amazon Linux 2 AMI (HVM)`
   - **Tipo de instância:** `t3.micro`
   - **Par de chaves (login):** `vockey`
   - **Configurações de rede** (selecione **Editar**):
     - **VPC:** `Lab VPC`
     - **Sub-rede:** `Public Subnet 1`
     - **Atribuir IP público automaticamente:** Habilitar
     - **Firewall (grupos de segurança):** Selecionar grupo de segurança existente → `Web Security Group`
4. Expanda **Detalhes avançados** e, em **Dados do usuário**, cole o código abaixo:

```bash
#!/bin/bash
# Install Apache Web Server and PHP
yum install -y httpd mysql php
# Download Lab files
wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-100-RESTRT-1/267-lab-NF-build-vpc-web-server/s3/lab-app.zip
unzip lab-app.zip -d /var/www/html/
# Turn on web server
chkconfig httpd on
service httpd start
``` 

| Recurso | Nome / Configuração | Detalhes |
| :--- | :--- | :--- |
| **Instância EC2** | `Web Server 1` | Tipo: `t3.micro` \| AMI: `Amazon Linux 2` |
| **Par de Chaves** | `vockey` | — |
| **VPC** | `Lab VPC` | — |
| **Sub-rede** | `Public Subnet 1` | IP público: Habilitado |
| **Grupo de Segurança** | `Web Security Group` | Regra HTTP liberada |

## Estrutura do projeto

```
.
├── versions.tf     # Versões do Terraform e do provider AWS
├── variables.tf    # Variáveis de entrada
├── main.tf         # Recursos (VPC, subnets, rotas, SG, EC2)
├── user_data.sh    # Script que instala e inicia o Apache + PHP
├── outputs.tf      # Saídas (IP, DNS e URL do servidor)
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
