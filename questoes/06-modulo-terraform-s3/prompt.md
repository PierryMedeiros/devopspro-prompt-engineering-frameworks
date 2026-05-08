[CONTEXT]
Empresa: Hill Valley Tech.
Time: plataforma, atendendo todos os squads.
Stack IaC: Terraform 1.6+, AWS provider 5.x.
Padrão interno publicado por Strickland (Head de Segurança e
Compliance), obrigatório em todo módulo novo:

- Tags obrigatórias em TODO recurso AWS:
  Owner, CostCenter, Environment.
- Prefixo "hvt-" no nome de todo recurso AWS.
- Para buckets S3, mandatório:
  - Encryption habilitada (SSE-S3 mínimo, SSE-KMS opcional via
    variável kms_key_arn).
  - Versioning ativo.
  - Block public access total (block_public_acls, block_public_policy,
    ignore_public_acls, restrict_public_buckets — todos true).
  - Logging configurado (target bucket parametrizável via variável;
    se não fornecido, logging desabilitado mas a variável precisa
    existir como opcional).
- Variáveis de entrada em variables.tf com description e type
  obrigatórios. Defaults só onde fizer sentido.

Restrições:
- Módulo será consumido por todos os squads — sem hardcode de
  ambiente, owner ou cost_center.
- Compatível com Terraform 1.6+ e AWS provider 5.x.
- Sem provider blocks dentro do módulo (consumidores definem
  o provider).
- Recurso principal nomeado "this".

[ACTION]
Criar um módulo Terraform reutilizável "s3-bucket" aderente a
esse padrão. Entregar 4 arquivos:

1. main.tf — aws_s3_bucket "this" + recursos auxiliares:
   - aws_s3_bucket_versioning
   - aws_s3_bucket_server_side_encryption_configuration
   - aws_s3_bucket_public_access_block
   - aws_s3_bucket_logging (condicional via count, baseado em
     logging_target_bucket != null && length() > 0)

2. variables.tf — todas as variáveis usadas pelo módulo, com
   description e type. Defaults somente em tags adicionais ({}),
   kms_key_arn (null) e logging_target_bucket (null).

3. outputs.tf — pelo menos:
   - bucket_id (nome do bucket, NÃO ARN)
   - bucket_arn
   - bucket_domain_name
   - bucket_regional_domain_name

4. examples/basic/main.tf — exemplo de uso consumindo o módulo
   por path relativo (../../), com module "logs_bucket" {} mostrando
   todas as variáveis obrigatórias preenchidas e tags adicionais.

[RESULT]
- Bucket nomeado como "hvt-${var.bucket_name}-${var.environment}".
- Tags merge entre common_tags (Owner, CostCenter, Environment)
  e tags adicionais opcionais (var.tags).
- Encryption padrão SSE-S3 (AES256); se kms_key_arn for fornecido,
  usa SSE-KMS com aws:kms.
- Versioning sempre Enabled.
- Public access block sempre todos os 4 atributos = true.
- Logging configurado com target bucket via variável; se
  logging_target_bucket for null/vazio, recurso de logging não
  é criado (count = 0).
- Toda variável tem description e type explícitos.
- Output bucket_id retorna o nome do bucket (não o ARN).
- Cabeçalho em cada arquivo indicando o caminho
  (ex.: "# main.tf").

[EXAMPLE]
Estilo do módulo VPC já existente na empresa, que serve como
gabarito de convenções:

  variable "environment" {
    description = "Nome do ambiente (dev, staging, production)"
    type        = string
  }

  locals {
    common_tags = {
      Owner       = var.owner
      CostCenter  = var.cost_center
      Environment = var.environment
    }
  }

  resource "aws_vpc" "this" {
    cidr_block = var.cidr_block
    tags = merge(local.common_tags, {
      Name = "hvt-vpc-${var.environment}"
    })
  }

Replicar fielmente:
- Bloco `locals { common_tags = { ... } }` com Owner, CostCenter,
  Environment vindo de var.owner, var.cost_center, var.environment.
- Padrão de variable: description em PT-BR, type explícito.
- Padrão de Name no merge: "hvt-<recurso>-${var.environment}".
- Recurso principal nomeado `this`.
- Sem nenhum aspect, dynamic block ou for_each "esperto" se
  count simples resolve.

Saída em 4 blocos de código, cada um com cabeçalho do caminho
do arquivo.
