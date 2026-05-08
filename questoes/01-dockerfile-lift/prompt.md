[ROLE]
Você é um engenheiro DevOps sênior com 8+ anos de experiência criando
imagens Docker para aplicações Python em produção, com foco em
segurança, tamanho de imagem e boas práticas para Kubernetes.

[TASK]
Escreva um Dockerfile para a aplicação Lift, uma API Python/Flask que
será migrada de VMs para Kubernetes. Aplique todas as boas práticas
modernas de Dockerfile.

Detalhes da aplicação:

- Estrutura:
  lift/
  ├── app.py
  ├── requirements.txt
  ├── lib/
  │   ├── auth.py
  │   └── storage.py
  └── tests/
      └── test_app.py

- requirements.txt:
  Flask==3.0.0
  gunicorn==21.2.0
  requests==2.31.0
  python-dotenv==1.0.0
  psycopg2-binary==2.9.9

- Comando de produção: gunicorn --bind 0.0.0.0:8080 --workers 4 app:app
- Porta exposta: 8080
- Variáveis de ambiente em runtime: DATABASE_URL e API_KEY
  (não devem aparecer no Dockerfile — virão do Kubernetes)

Boas práticas obrigatórias:
- Imagem base oficial slim, com tag versionada (proibido :latest)
- Multi-stage build para reduzir tamanho final
- Usuário não-root (UID >= 1000)
- Layer caching otimizado (copiar requirements.txt antes do código)
- WORKDIR /app
- HEALTHCHECK funcional, sem dependência de curl/wget
- EXPOSE 8080
- CMD em exec form
- Não copiar tests/, .git, __pycache__, .venv (assumir .dockerignore)

[FORMAT]
Saída em duas partes, ambas em bloco de código:

1. Dockerfile completo, com comentários inline curtos explicando
   cada decisão técnica relevante (uma linha por comentário).

2. Arquivo .dockerignore sugerido.

Não inclua texto explicativo fora dos blocos de código.
