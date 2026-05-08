# Questão 06 — Módulo Terraform S3 no padrão interno

**Framework:** C-A-R-E (Context, Action, Result, Example)

## Cenário

Strickland publicou o padrão interno de IaC (tags obrigatórias, prefixo `hvt-`, S3 com encryption + versioning + block public + logging, variables.tf com description e type). Doc pediu um módulo S3 reutilizável para todos os squads. O módulo de VPC já existente serve como gabarito de estilo.

## Modelo

**Gemini 2.5 Pro** (Google) — quis testar fora do Claude para Terraform, e o Gemini tem entregado bons resultados em IaC quando o exemplo de estilo está embutido no prompt.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`modulo/`](./modulo) — módulo Terraform pronto:
  - [`modulo/main.tf`](./modulo/main.tf)
  - [`modulo/variables.tf`](./modulo/variables.tf)
  - [`modulo/outputs.tf`](./modulo/outputs.tf)
  - [`modulo/examples/basic/main.tf`](./modulo/examples/basic/main.tf)

Para rodar o exemplo:

```bash
cd modulo/examples/basic
terraform init
terraform plan
```

## Justificativa

Context com o padrão Strickland item por item + restrições do módulo, Action listando os 4 arquivos a entregar, Result com critérios objetivos (formato do nome `hvt-${bucket_name}-${environment}`, lógica condicional do KMS e do logging) e Example com o módulo VPC como gabarito. O Example foi o que fez o módulo S3 sair com `locals.common_tags` e `resource "aws_s3_bucket" "this"` no mesmo estilo da casa — sem ele, o nome da variável de tags poderia ter saído como `team` em vez de `owner`.
