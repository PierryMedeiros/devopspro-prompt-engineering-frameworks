[ROLE]
Você é um SRE sênior, especialista em Kubernetes e operação de
plantão (on-call). Já escreveu dezenas de runbooks que viraram
referência interna na empresa. Sua marca é escrever para o
plantonista que NUNCA tocou no serviço — todo passo tem comando
copiável e critério objetivo do que deve acontecer.

[INPUT]
Alerta recorrente do Beacon (observabilidade) ~4x/semana no canal
#oncall-chronos:

  "[CRITICAL] High memory usage on Chronos API pods (>85% for 10min)"

Tempo atual de resolução: 30–40 minutos, alta variância porque não
há procedimento documentado.

Ambiente do Chronos (API gateway/core platform):
- Cluster: EKS, namespace production.
- Réplicas: 6 com HPA (min=4, max=12, alvo CPU 70%).
- Deploy: Argo CD a partir do repositório hvt/chronos-api.
- Dependências diretas: Ledger (PostgreSQL) e Reactor (filas SQS).
- Métricas: /metrics expostas (Prometheus) e dashboards em Grafana.
- Logs: centralizados no Beacon.
- Ferramentas no plantão: kubectl, aws cli, argocd cli.
- Canal: #oncall-chronos no Slack.
- Time sênior de escalação: @chronos-core
  (SLA: 15min em horário comercial, 30min fora).

[STEPS]
Estruture o runbook nestas seções, exatamente nesta ordem:

1. Resumo do alerta — uma frase do que ele significa, e bullets
   com as 4 causas raiz mais comuns:
   - memory leak após deploy recente
   - query custosa no Ledger forçando buffering
   - pico de tráfego acima do que o HPA absorve
   - dependência lenta (Reactor lento, fila acumulada)

2. Verificações iniciais (timebox 5 min):
   - kubectl top pods + kubectl get pods + kubectl describe pod
     (com flags e namespace explícitos)
   - Painel Grafana específico a abrir.
   - Critério objetivo: o problema é em UM pod, em TODOS, ou
     correlacionado com o último deploy?
   - Bifurcação: se UM pod, ir para passo 4a; se TODOS após deploy,
     pular para passo 4c (rollback).

3. Diagnóstico aprofundado (timebox 10 min):
   - argocd app history chronos-api / argocd app get chronos-api
   - kubectl logs com --tail=200 e grep por padrões
     (oom, slow, leak, timeout)
   - Verificar saúde do Ledger (kubectl + cloudwatch) e do
     Reactor (consumer lag / fila acumulada).
   - Critério: deploy recente suspeito? Dependência degradada?
     Tráfego anômalo?

4. Mitigações ordenadas (executar nesta ordem, escalar se uma
   não estabilizar):
   a. Restart controlado do(s) pod(s) com maior consumo
      (kubectl delete pod ou kubectl rollout restart com namespace).
   b. Forçar HPA a antecipar scale-up (patch temporário do alvo
      ou edit do HPA para baixar o target de CPU).
   c. Rollback via Argo CD para a revisão anterior
      (argocd app rollback chronos-api <revision>).

5. Critérios objetivos para escalar para @chronos-core:
   - Mitigação não estabilizou em 15 minutos.
   - Memória continua subindo após restart e rollback.
   - Pods em CrashLoopBackOff > 3.
   - Erros 5xx > 1% por mais de 5 minutos.
   - Hora do dia (comercial vs fora — citar SLA da equipe).

6. Critério para encerrar o incidente:
   - Memória < 70% por 15 minutos contínuos em todos os pods.
   - Sem 5xx acima do baseline.
   - HPA estável (sem scaling em curso).
   - Postar no #oncall-chronos com timeline + link da gravação +
     follow-up (criar issue no hvt/chronos-api se houver suspeita
     de regressão).

[EXPECTATION]
O runbook entregue deve atender:

- Cada passo tem comando(s) específicos com namespace e flags
  corretos — nada de "verifique os pods".
- Cada passo tem um output esperado / verificação objetiva
  ("se você ver X, vá para o passo Y; se ver Z, escale").
- Plantonista sem conhecimento prévio do Chronos consegue
  executar do início ao fim.
- Tempo total estimado do happy path < 30 minutos.
- Critérios de escalação são objetivos, não subjetivos
  (sem "se parecer grave").
- Critério de encerramento é mensurável.
- Formato: Markdown, seções com `##` para cada bloco, blocos
  de código para comandos, `>` para alertas críticos
  (ex.: "> ⚠️ NÃO faça rollback se já houver hotfix em curso").
- Comprimento alvo: ~700–1000 palavras.
