[TASK]
Analisar o breakdown de custos AWS abaixo (último mês fechado) e
produzir um relatório executivo de oportunidades de redução de custo
cloud, priorizadas por impacto financeiro.

CSV de entrada:
servico,categoria,custo_mensal_usd,uso_medio_pct,observacao
EC2 reservada,compute,4200,72,contrato de 1 ano
EC2 on-demand,compute,8200,45,workloads variaveis
EKS,compute,6700,58,3 clusters
RDS PostgreSQL,databases,8200,62,multi-AZ
ElastiCache Redis,databases,2100,40,cluster de producao
S3 Standard,storage,3100,,5 buckets principais
EBS gp3,storage,1600,68,volumes de producao
CloudWatch Logs,observability,2800,,retencao de 90 dias
CloudWatch Metrics,observability,900,,
Data Transfer Out,network,1900,,trafego entre regioes
NAT Gateway,network,1200,,3 gateways ativos
Lambda,compute,900,30,~12M invocacoes/mes

Custo total mensal = soma dos 12 itens (calcular e usar como
denominador para os percentuais).

[ACTION]
Para cada oportunidade identificada:
1. Calcular economia mensal estimada em USD (faixa: min–max) e
   também em % da conta total.
2. Classificar esforço como Baixo, Médio ou Alto, usando este
   critério explícito:
   - Baixo: mudança de configuração / ajuste de retenção / lifecycle.
   - Médio: otimização que exige análise de uso por workload ou
     compromisso financeiro (Savings Plans, RIs).
   - Alto: refatoração arquitetural ou migração entre serviços.
3. Listar riscos e pré-requisitos (ex.: teste de carga, janela de
   manutenção, dependência de outro time, validação de compliance).
4. Ordenar oportunidades em ordem decrescente de economia média.
5. Ao final, somar a economia média das oportunidades de esforço
   Baixo + Médio e indicar se a meta de 15% é atingível só com elas
   ou se demanda algum item de esforço Alto.
6. Recomendar 3 a 5 frentes para começar amanhã, priorizando Baixo
   risco operacional e maior impacto financeiro.

[GOAL]
Atingir 15% de redução do custo cloud (~US$ 6.270/mês) até o fim do
trimestre, sem degradar SLA. O relatório precisa permitir que Goldie
(CEO) e Doc Brown (CTO) decidam, na mesma reunião, em quais frentes
o time vai começar a trabalhar amanhã. Tom executivo: cada linha
sustenta uma decisão. Sem hedge, sem "depende".

Formato esperado:
- Tabela ordenada com colunas:
  Oportunidade | Economia mensal (USD) | % da conta | Esforço |
  Riscos / Pré-requisitos
- Resumo executivo de 3 a 5 linhas com a recomendação final.
- Soma final mostrando se Baixo+Médio já fecha a meta.
