[TASK]
Escrever a query SQL (PostgreSQL) para o relatório de transações dos
últimos 6 meses corridos, que Jennifer (PM) vai apresentar à CEO.

Schema das tabelas envolvidas:

  CREATE TABLE transactions (
    id              BIGSERIAL PRIMARY KEY,
    customer_id     BIGINT NOT NULL REFERENCES customers(id),
    category        VARCHAR(32) NOT NULL,
    amount_cents    BIGINT NOT NULL,
    status          VARCHAR(16) NOT NULL,
    payment_method  VARCHAR(16),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at    TIMESTAMPTZ
  );

  CREATE INDEX idx_transactions_created_at ON transactions(created_at);
  CREATE INDEX idx_transactions_status     ON transactions(status);
  CREATE INDEX idx_transactions_category   ON transactions(category);

  CREATE TABLE customers (
    id          BIGSERIAL PRIMARY KEY,
    segment     VARCHAR(16) NOT NULL,
    country     CHAR(2) NOT NULL,
    signup_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

Categorias em produção (todas devem aparecer no resultado quando
houver dados): subscription, one_time, refund, credit_adjustment.

Data de referência ("hoje") fixa no relatório: 2026-04-24.

[ACTION]
1. Filtrar somente transações com status = 'completed'.
2. Filtrar pelos últimos 6 meses corridos a partir de 2026-04-24:
   created_at >= DATE '2026-04-24' - INTERVAL '6 months'
   created_at <  DATE '2026-04-24' + INTERVAL '1 day' (incluir hoje)
3. Agrupar por mês (formato YYYY-MM, baseado em created_at em UTC) e
   por categoria.
4. Trazer 2 métricas por linha:
   - quantidade de transações (COUNT(*))
   - volume total em reais com 2 casas decimais
     (ROUND(SUM(amount_cents)::numeric / 100, 2))
5. Ordenar por mês crescente, depois categoria crescente.
6. NÃO fazer JOIN com customers — segmento/país não entram nesse
   recorte (evita custo desnecessário).
7. Usar to_char(created_at, 'YYYY-MM') como rótulo do mês.
8. Incluir comentário SQL explicando a janela de 6 meses e os
   índices que sustentam o filtro.

[GOAL]
A query precisa:
- Rodar em segundos (volume produtivo, 6 meses), aproveitando os
  índices existentes (idx_transactions_created_at,
  idx_transactions_status).
- Produzir resultado pronto para um slide executivo, sem
  pós-processamento em planilha.
- Permitir que Jennifer e Goldie leiam crescimento mês-a-mês por
  categoria de forma direta (recomendar mês como primeira coluna,
  formato YYYY-MM).
- Virar item de menu mensal — então prefira clareza sobre
  micro-otimização exótica.

Formato esperado: bloco SQL único, executável, com comentários
inline explicando os filtros principais e a estratégia de índice.
