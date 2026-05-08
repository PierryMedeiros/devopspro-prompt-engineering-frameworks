# Resumo das mudanças (BEFORE → AFTER)

| Problema do BEFORE | Como o AFTER corrige |
|---|---|
| `replicas: 1` (single point of failure) | `replicas: 3` no Deployment + HPA min=3, max=12, alvo CPU 70% |
| `image: chronos-api:latest` (não rastreável) | `image: chronos-api:2.48.0` versão semântica explícita |
| `imagePullPolicy` ausente (default Always com `:latest`) | `imagePullPolicy: IfNotPresent` (rastreável e cache-friendly) |
| `DB_PASSWORD` e `JWT_SECRET` em plaintext | `secretKeyRef` apontando para Secret `chronos-api-secrets` |
| Sem `resources` (risco de OOM e noisy neighbor) | `requests` 250m/512Mi e `limits` 1000m/1Gi |
| Sem `livenessProbe` | HTTP GET `/healthz` com falha após 3 tentativas |
| Sem `readinessProbe` (entrava em rota antes de pronto) | HTTP GET `/readyz` antes de receber tráfego |
| Sem `securityContext` (roda como root) | `runAsNonRoot`, UID 10001, `readOnlyRootFilesystem`, drop ALL caps |
| `seccompProfile` não definido | `RuntimeDefault` (alinhado com PSA restricted) |
| Sem espalhamento entre zonas | `topologySpreadConstraints` por zone, `maxSkew: 1` |
| `terminationGracePeriodSeconds` implícito | Explícito em 30s para drenar conexões no rolling update |
| Strategy default | `RollingUpdate` com `maxUnavailable: 1` e `maxSurge: 1` |
| Sem labels padrão | `app.kubernetes.io/{name,version,managed-by}` em metadata e template |
