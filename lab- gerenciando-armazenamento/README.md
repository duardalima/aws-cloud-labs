# Lab AWS: Gerenciar o armazenamento (EBS Snapshots + S3 Sync/Versioning)

Infraestrutura como código (Terraform) do laboratório **"Gerenciar o armazenamento"**.

## Arquitetura

- VPC com sub-rede pública, Internet Gateway e route table
- EC2 **Command Host**: administra os recursos (role com permissões de snapshots/start/stop); já vem com `snapshotter_v2.py`
- EC2 **Processor**: perfil de instância `S3BucketAccess` com acesso ao bucket
- Bucket S3 (nome único gerado automaticamente), acesso público bloqueado
- Security Group liberando SSH apenas para as faixas do **EC2 Instance Connect** da região

## Como usar

```bash
terraform init
terraform apply
terraform output
```

Conecte-se pelo console (EC2 > Conectar > EC2 Instance Connect) ou pelo output `connect_command_host`.

Nas instâncias, `$S3_BUCKET_NAME` já está definido. Os valores de `VOLUME-ID` e `INSTANCE-ID` saem em `terraform output`.

## Mapeamento com o lab

| Tarefa | Onde |
|---|---|
| 1.1 Criar bucket S3 | `aws_s3_bucket.images` |
| 1.2 Perfil de instância no Processor | `aws_iam_instance_profile.processor` |
| 2.1 – 2.4 Snapshots / cron / retenção | Executar os comandos no Command Host (`snapshotter_v2.py` em `/home/ec2-user`) |
| 3 Desafio: sync + versionamento | Executar no Processor. Para pular o `put-bucket-versioning`, use `-var enable_s3_versioning=true` |

## Limpeza

```bash
terraform destroy
```

> Se o cron do lab ainda estiver ativo, rode `crontab -r` e apague os snapshots restantes antes (snapshots criados fora do Terraform **não** são removidos pelo destroy e geram custo).
