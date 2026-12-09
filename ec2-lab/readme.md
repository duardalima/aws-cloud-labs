# Lab AWS: Amazon EC2 (Servidor Web, Monitoramento, Resize e Termination Protection)

Este laboratório apresenta uma visão geral básica de como executar, redimensionar, gerenciar e monitorar uma instância do Amazon EC2.

O Amazon Elastic Compute Cloud (Amazon EC2) é um serviço da web que fornece capacidade computacional redimensionável na nuvem. Ele foi projetado para facilitar a computação em nuvem na escala da web para os desenvolvedores.

## Objetivos do Laboratório

* Iniciar um servidor web com proteção contra encerramento ativada
* Monitorar sua instância do EC2
* Modificar o grupo de segurança que seu servidor web está usando para permitir acesso HTTP
* Redimensionar sua instância do Amazon EC2 de acordo com a necessidade
* Testar a proteção contra encerramento
* Terminar a instância do EC2

# Lab Amazon EC2: o que eu aprendi

Neste laboratório da AWS eu executei, monitorei, redimensionei e encerrei uma instância Amazon EC2 com um servidor web Apache. Aqui eu documento o que aprendi e reproduzo a mesma arquitetura em Terraform (infraestrutura como código).

## Passo a Passo da Implementação 

### O que eu aprendi

### 1. Como iniciar uma instância EC2
- **AMI (Amazon Machine Image):** é o modelo da instância. Inclui o volume raiz (sistema operacional e aplicações), as permissões de uso e o mapeamento dos volumes. Usei o Amazon Linux 2023.
- **Tipo de instância:** combinação de CPU, memória, armazenamento e rede. Comecei com `t3.micro` (2 vCPUs e 1 GiB de memória).
- **Par de chaves:** é usado para fazer login via SSH. No lab não foi necessário, porque não acessei a instância por login. Remover o SSH também reforça a segurança.
- **User data:** script executado quando a instância inicia. Usei para instalar o Apache (httpd), habilitá-lo no boot e criar uma página web simples, tudo automático.
- **EBS:** o disco virtual conectado pela rede. O volume raiz começou com 8 GiB.

### 2. Monitoramento
- **Status checks:** o EC2 verifica automaticamente problemas de hardware e software. Aprendi a diferença entre *System reachability* (o host da AWS) e *Instance reachability* (o sistema operacional da instância).
- **CloudWatch:** o EC2 envia métricas automaticamente. O monitoramento básico tem intervalo de 5 minutos, e o detalhado, de 1 minuto.
- **Get Instance Screenshot:** mostra o que apareceria no console da instância. É útil para diagnosticar problemas quando não consigo acessar via SSH ou RDP.

### 3. Security group funciona como firewall
- Sem regra de entrada, a página não abriu. O motivo era a porta 80 (HTTP) bloqueada.
- Ao adicionar a regra HTTP (porta 80, origem IPv4 em qualquer lugar), a página passou a abrir.
- As regras podem ser alteradas a qualquer momento e valem imediatamente para todas as instâncias associadas ao grupo.
- Security groups são *stateful*: bloqueiam por padrão tudo que não foi explicitamente permitido na entrada.

### 4. Redimensionamento
- Para trocar o tipo da instância, preciso **interrompê-la** antes (no console). Passei de `t3.micro` para `t3.small`, que tem o dobro de memória.
- Instância interrompida **não gera cobrança de computação**, mas o armazenamento EBS conectado continua sendo cobrado.
- Também aumentei o volume EBS de 8 GiB para 10 GiB. O volume pode ser aumentado, mas não reduzido.

### 5. Proteção contra encerramento
- *Stop* e *Terminate* são diferentes: uma instância terminada é excluída e não pode ser reiniciada nem reconectada.
- Com a proteção ativada, a tentativa de encerrar falhou com erro. Isso evita exclusões acidentais.
- Para encerrar, é preciso desativar a proteção antes (uma etapa extra e proposital).
- Por padrão, o volume raiz EBS é excluído junto com a instância.

``

## Reproduzindo com Terraform

Pré-requisitos: Terraform >= 1.5 e credenciais AWS configuradas.

```bash
terraform init
terraform apply
```

A URL do servidor aparece no output `web_url` (aguarde 1 a 2 minutos).

| Etapa do lab | Equivalente no Terraform |
|---|---|
| Iniciar instância com proteção | `terraform apply` (padrões: `t3.micro`, 8 GiB, proteção ativa) |
| Acesso bloqueado, depois liberado | `-var enable_http=false` e depois `-var enable_http=true` |
| Redimensionar | `-var instance_type=t3.small -var root_volume_size=10` |
| Testar a proteção | `terraform destroy` falha enquanto a proteção estiver ativa |
| Encerrar | `terraform apply -var termination_protection=false` e depois `terraform destroy` |

Os status checks, as métricas do CloudWatch e a captura de tela continuam sendo observados no console.

## Principais aprendizados em uma frase

O EC2 permite ajustar capacidade conforme a necessidade (tipo de instância e disco), o security group controla o acesso de rede, o monitoramento ajuda no diagnóstico e a proteção contra encerramento evita erros caros.

## Custos

Os recursos geram cobrança fora do nível gratuito. Execute `terraform destroy` ao terminar.
