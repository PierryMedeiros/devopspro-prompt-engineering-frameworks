# Relatório de redução de custos cloud — Hill Valley Tech

> Custo total mensal: **US$ 41.800**. Meta de 15% = **US$ 6.270/mês**.

## Oportunidades priorizadas por impacto

| # | Oportunidade | Economia mensal (USD) | % da conta | Esforço | Riscos / Pré-requisitos |
|---|---|---|---|---|---|
| 1 | Migrar EC2 on-demand (45% util) para Savings Plans 1y + Spot para batch | 2.500 – 3.300 | 6,0 – 7,9% | Médio | Análise de workload variável; Spot exige tolerância a interrupção; commitment financeiro de 1 ano |
| 2 | Reduzir retenção CloudWatch Logs de 90d para 30d + export contínuo para S3 IA | 1.500 – 1.900 | 3,6 – 4,5% | Baixo | Validar requisito de compliance/forensics; ajustar dashboards que olham >30d |
| 3 | Consolidar 3 clusters EKS em 2 + right-sizing de node groups (uso médio 58%) | 1.200 – 1.700 | 2,9 – 4,1% | Alto | Redesign de tenancy; janela de manutenção; coordenação entre squads |
| 4 | RDS PostgreSQL: RIs 1y + revisar storage IOPS provisionado | 1.000 – 1.500 | 2,4 – 3,6% | Médio | Manter multi-AZ; commitment financeiro; validar baseline antes |
| 5 | S3 Standard → Lifecycle para Standard-IA / Glacier (5 buckets) | 800 – 1.200 | 1,9 – 2,9% | Baixo | Mapear padrão de acesso por bucket; cuidado com buckets de logs ativos |
| 6 | ElastiCache Redis: right-sizing (uso médio 40%) | 500 – 700 | 1,2 – 1,7% | Médio | Validar headroom para picos; teste de carga curto |
| 7 | Data Transfer Out: VPC endpoints + revisar tráfego inter-região | 400 – 700 | 1,0 – 1,7% | Médio | Mapear tráfego origem-destino; alterações em route tables |
| 8 | NAT Gateway: consolidar de 3 para 2 + endpoints S3/DynamoDB | 350 – 600 | 0,8 – 1,4% | Médio | Revisão de design de AZ; cuidado com SPOF se reduzir demais |
| 9 | CloudWatch Metrics: revisar custom metrics e alta cardinalidade | 200 – 400 | 0,5 – 1,0% | Baixo | Inventariar métricas em uso; remover dimensions desnecessárias |
| 10 | Lambda: consolidar funções de baixo throughput + memória | 150 – 300 | 0,4 – 0,7% | Baixo | Cold start em picos pontuais |

**Itens deliberadamente fora**: EC2 reservada (72% util, contrato em vigor) e EBS gp3 (já é a geração otimizada e uso 68%) — ganho marginal não justifica esforço.

## Soma por nível de esforço (média da faixa)

| Nível | Itens | Economia média/mês | % da conta |
|---|---|---|---|
| Baixo | #2, #5, #9, #10 | ~3.200 | ~7,7% |
| Médio | #1, #4, #6, #7, #8 | ~5.475 | ~13,1% |
| Alto | #3 | ~1.450 | ~3,5% |

**Baixo + Médio = ~US$ 8.675/mês (~20,8% da conta).** A meta de 15% é atingível **sem nenhum item de esforço Alto.**

## Recomendação executiva (próximas 2 semanas)

1. Subir **#2 e #5** já amanhã — são mudanças de configuração, baixo risco, ~US$ 2.000–3.100/mês juntas.
2. Em paralelo, time de FinOps fecha **#1** (Savings Plans + Spot) — sozinho cobre quase metade da meta.
3. **#4** (RIs do RDS) entra na semana 2, depois de validar baseline de uso.
4. Manter **#3 (EKS)** como projeto de trimestre, fora do escopo da meta — foco operacional, não custo.
5. Esperado para o fim do mês: **15–18% de redução**, mantendo SLA, sem dependência de aprovação de mudança arquitetural.
