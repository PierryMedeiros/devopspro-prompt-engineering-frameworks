[BEFORE]
Manifest atual do Chronos em produção, escrito por George há 3 anos
e nunca atualizado:

apiVersion: apps/v1
kind: Deployment
metadata:
  name: chronos-api
  namespace: production
spec:
  replicas: 1
  selector:
    matchLabels:
      app: chronos-api
  template:
    metadata:
      labels:
        app: chronos-api
    spec:
      containers:
      - name: api
        image: chronos-api:latest
        ports:
        - containerPort: 8080
        env:
        - name: DB_PASSWORD
          value: "P@ssw0rd2023!"
        - name: JWT_SECRET
          value: "hvt-jwt-prod-secret"

Problemas presentes neste estado:
- replicas: 1 — sem alta disponibilidade.
- image: chronos-api:latest — não rastreável, deploys imprevisíveis.
- Secrets em plaintext (DB_PASSWORD, JWT_SECRET) dentro do manifest.
- Sem resource requests/limits — risco de noisy neighbor e OOM.
- Sem liveness/readiness probes — pods entram em rota antes de prontos.
- Sem securityContext — roda como root.
- Sem antiAffinity / topologySpreadConstraints — réplicas (quando tiver
  mais de uma) podem cair todas no mesmo node.

[AFTER]
Manifest moderno, aderente ao padrão Kubernetes de produção da
Hill Valley Tech:

- replicas mínimas: 3, com HorizontalPodAutoscaler separado
  (min=3, max=12, alvo CPU 70%).
- Imagem versionada: chronos-api:2.48.0 (proibido :latest).
- imagePullPolicy: IfNotPresent.
- DB_PASSWORD e JWT_SECRET vindos de um Secret separado
  chronos-api-secrets, referenciados via secretKeyRef.
- resources.requests e resources.limits para cpu e memory
  (sugestão para API Python/Flask em produção:
  requests cpu=250m memory=512Mi, limits cpu=1000m memory=1Gi —
  ajustar com justificativa em comentário se mudar).
- livenessProbe (HTTP GET /healthz) e readinessProbe
  (HTTP GET /readyz), ambas com initialDelaySeconds, periodSeconds,
  timeoutSeconds e failureThreshold definidos.
- securityContext em pod e container:
  - runAsNonRoot: true
  - runAsUser: 10001
  - runAsGroup: 10001
  - fsGroup: 10001
  - readOnlyRootFilesystem: true
  - allowPrivilegeEscalation: false
  - capabilities: drop: [ALL]
  - seccompProfile: { type: RuntimeDefault }
- Volume emptyDir montado em /tmp para suportar
  readOnlyRootFilesystem.
- topologySpreadConstraints por zone (maxSkew=1, whenUnsatisfiable:
  ScheduleAnyway).
- Labels padrão:
  app.kubernetes.io/name: chronos-api
  app.kubernetes.io/version: "2.48.0"
  app.kubernetes.io/managed-by: argo-cd
- terminationGracePeriodSeconds: 30 (drenar conexões em rolling
  update).
- strategy RollingUpdate com maxUnavailable=1 e maxSurge=1.

[BRIDGE]
Reescreva o manifest acima saindo do estado [BEFORE] para o estado
[AFTER]. Entregar 4 artefatos, em blocos de código separados:

1. Deployment modernizado (YAML completo).
2. Secret separado chronos-api-secrets — usar placeholders
   `<BASE64_DB_PASSWORD>` e `<BASE64_JWT_SECRET>`. NÃO inventar
   valores reais nem reaproveitar os do BEFORE.
3. HorizontalPodAutoscaler para o Deployment.
4. Resumo das mudanças: tabela de 2 colunas
   (Problema do BEFORE | Como o AFTER corrige), uma linha curta por
   mudança.

Restrições absolutas:
- NÃO usar :latest em nenhum lugar.
- NÃO copiar os valores plaintext do BEFORE para o Secret.
- NÃO inventar versão de imagem nova — usar exatamente
  chronos-api:2.48.0.
- Manter o nome do Deployment (chronos-api) e namespace (production).
