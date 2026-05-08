# syntax=docker/dockerfile:1.7

# ===== Stage 1: builder =====
# python:3.12-slim equilibra tamanho e compatibilidade com wheels do PyPI
FROM python:3.12-slim AS builder

# Não escrever .pyc e desligar buffer de stdout/stderr (logs limpos no K8s)
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# build-essential cobre extensões C de psycopg2-binary e dependências transitivas
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copiar requirements.txt antes do código maximiza o cache de layer
COPY requirements.txt .
RUN pip install --prefix=/install --no-cache-dir -r requirements.txt

# ===== Stage 2: runtime =====
# Imagem final fica enxuta — sem build-essential, sem cache do pip
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/usr/local/bin:$PATH"

# Usuário não-root com UID/GID acima de 1000 (compatível com PSP/PSA restricted)
RUN groupadd --system --gid 10001 lift \
    && useradd --system --uid 10001 --gid lift --home-dir /app lift

WORKDIR /app

# Copiar dependências instaladas no stage anterior
COPY --from=builder /install /usr/local

# Copiar somente o que roda em produção (tests/ excluído via .dockerignore)
COPY --chown=lift:lift app.py ./
COPY --chown=lift:lift lib/ ./lib/

USER lift

EXPOSE 8080

# Healthcheck via stdlib do Python evita instalar curl/wget na imagem final
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD python -c "import urllib.request,sys; \
sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8080/healthz', timeout=3).status == 200 else 1)"

# Exec form — o gunicorn vira PID 1 e recebe sinais do K8s diretamente
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "4", \
     "--access-logfile", "-", "--error-logfile", "-", "app:app"]
