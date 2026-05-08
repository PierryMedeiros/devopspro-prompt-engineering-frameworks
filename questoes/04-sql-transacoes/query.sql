-- Relatório mensal de transações por categoria — Ledger
-- Janela: últimos 6 meses corridos a contar de 2026-04-24 (inclusivo)
-- Status considerado: 'completed' apenas
-- Índices aproveitados: idx_transactions_created_at (range scan na janela
-- de 6 meses), idx_transactions_status (filtro status = 'completed').
-- Não envolve customers: segmento/país não entram no recorte.

WITH janela AS (
    -- Limites da janela mantidos como CTE para deixar o intervalo
    -- explícito ao revisor e fácil de parametrizar no futuro.
    SELECT
        (DATE '2026-04-24' - INTERVAL '6 months')::timestamptz AS inicio,
        (DATE '2026-04-24' + INTERVAL '1 day')::timestamptz   AS fim
)
SELECT
    to_char(t.created_at AT TIME ZONE 'UTC', 'YYYY-MM')        AS mes,
    t.category                                                 AS categoria,
    COUNT(*)                                                   AS qtd_transacoes,
    ROUND(SUM(t.amount_cents)::numeric / 100, 2)               AS volume_reais
FROM transactions t
CROSS JOIN janela j
WHERE t.status     = 'completed'
  AND t.created_at >= j.inicio
  AND t.created_at <  j.fim
GROUP BY mes, t.category
ORDER BY mes ASC, categoria ASC;
