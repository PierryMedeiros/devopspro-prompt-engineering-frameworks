# Questão 05 — Modernizar deployment legado do Chronos

**Framework:** B-A-B (Before, After, Bridge)

## Cenário

Doc Brown puxou o manifest do Chronos numa revisão e caiu no Deployment que o George escreveu há 3 anos. Hoje tem `replicas: 1`, `:latest`, secrets em plaintext, sem probes, sem resourcing, sem securityContext. A versão moderna precisa atender o padrão de produção da empresa.

## Modelo

**Claude Sonnet 4.5** (Anthropic) — escolhi por entregar YAML K8s aderente a securityContext, probes e topology spread, e por separar Secret e HPA em arquivos quando peço.

## Arquivos

- [`prompt.md`](./prompt.md) — prompt enviado ao modelo
- [`deployment.yaml`](./deployment.yaml) — Deployment modernizado
- [`secret.yaml`](./secret.yaml) — Secret separado com placeholders
- [`hpa.yaml`](./hpa.yaml) — HorizontalPodAutoscaler
- [`resumo-mudancas.md`](./resumo-mudancas.md) — tabela problema → correção

## Justificativa

Before com o manifest legado + lista dos 7 problemas presentes, After com a especificação completa do estado-alvo (valores concretos: replicas 3, cpu 250m, UID 10001, etc), e Bridge dizendo o que entregar (Deployment + Secret + HPA + resumo) e o que NÃO fazer (sem `:latest`, sem inventar valor de Secret). Listar os problemas no Before foi o que forçou o output a corrigir cada item — sem essa lista, "modernizar" vira interpretação aberta e o resultado fica diferente cada vez.

Primeira tentativa veio sem `seccompProfile` e sem `topologySpreadConstraints`. Adicionei essas duas exigências explícitas no After e o segundo run cobriu.
