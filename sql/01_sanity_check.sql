-- WealthTech | 01 - Sanity check e profiling
-- SQLite | Executar após a carga do Python, antes da criação das views.
-- Consultas somente de leitura. Resultados de referência: base sintética final.

-- 1. Volumetria: conferir a carga das 14 tabelas físicas.
SELECT 'Dim_Assessores_Canais' AS tabela, COUNT(*) AS total_linhas FROM Dim_Assessores_Canais
UNION ALL SELECT 'Dim_Clientes', COUNT(*) FROM Dim_Clientes
UNION ALL SELECT 'Dim_Produtos', COUNT(*) FROM Dim_Produtos
UNION ALL SELECT 'Dim_Fundos_CVM', COUNT(*) FROM Dim_Fundos_CVM
UNION ALL SELECT 'Dim_Research', COUNT(*) FROM Dim_Research
UNION ALL SELECT 'Dim_Research_Ativos', COUNT(*) FROM Dim_Research_Ativos
UNION ALL SELECT 'Fato_Historico_Precos', COUNT(*) FROM Fato_Historico_Precos
UNION ALL SELECT 'Fato_Benchmarks', COUNT(*) FROM Fato_Benchmarks
UNION ALL SELECT 'Fato_Custodia', COUNT(*) FROM Fato_Custodia
UNION ALL SELECT 'Fato_NPS', COUNT(*) FROM Fato_NPS
UNION ALL SELECT 'Fato_Performance_Comercial', COUNT(*) FROM Fato_Performance_Comercial
UNION ALL SELECT 'Fato_Open_Finance', COUNT(*) FROM Fato_Open_Finance
UNION ALL SELECT 'Fato_DRE', COUNT(*) FROM Fato_DRE
UNION ALL SELECT 'Fato_Comercial_Mensal', COUNT(*) FROM Fato_Comercial_Mensal;

-- 2. Integridade referencial: posições sem cliente ou produto correspondente.
-- Esperado: 0 em ambas as contagens.
SELECT COUNT(*) AS posicoes_sem_cliente
FROM Fato_Custodia f
LEFT JOIN Dim_Clientes c ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL;

SELECT COUNT(*) AS posicoes_sem_produto
FROM Fato_Custodia f
LEFT JOIN Dim_Produtos p ON f.id_produto = p.id_produto
WHERE p.id_produto IS NULL;

-- 3. Unicidade: consultas devem retornar nenhuma linha.
SELECT id_cliente, COUNT(*) AS repeticoes
FROM Dim_Clientes
GROUP BY id_cliente HAVING COUNT(*) > 1;

SELECT id_produto, COUNT(*) AS repeticoes
FROM Dim_Produtos
GROUP BY id_produto HAVING COUNT(*) > 1;

SELECT id_custodia, COUNT(*) AS repeticoes
FROM Fato_Custodia
GROUP BY id_custodia HAVING COUNT(*) > 1;

SELECT id_produto, data_historico, COUNT(*) AS repeticoes
FROM Fato_Historico_Precos
GROUP BY id_produto, data_historico HAVING COUNT(*) > 1;

-- NNM: uma linha por cliente/mês na base simulada.
SELECT id_cliente, mes_referencia, COUNT(*) AS repeticoes
FROM Fato_Performance_Comercial
GROUP BY id_cliente, mes_referencia HAVING COUNT(*) > 1;

-- 4. Completude e validade: esperado 0 em cada consulta.
SELECT COUNT(*) AS posicoes_com_nulo
FROM Fato_Custodia
WHERE id_custodia IS NULL OR id_cliente IS NULL OR id_produto IS NULL
   OR valor_atual_mercado IS NULL OR valor_aplicado_inicial IS NULL
   OR lucro_prejuizo_reais IS NULL;

SELECT COUNT(*) AS notas_nps_invalidas
FROM Fato_NPS
WHERE nota_nps IS NULL OR nota_nps NOT BETWEEN 0 AND 10
   OR nota_nps <> CAST(nota_nps AS INTEGER);

-- 5. Totais financeiros da custódia (snapshot de 30/09/2026).
-- Rentabilidade = resultado / capital aplicado; não é média de retornos.
SELECT COUNT(*) AS posicoes,
       COUNT(DISTINCT id_cliente) AS clientes_com_posicoes,
       (SELECT COUNT(*) FROM Dim_Clientes) - COUNT(DISTINCT id_cliente) AS clientes_sem_posicoes,
       ROUND(SUM(valor_aplicado_inicial), 2) AS capital_aplicado,
       ROUND(SUM(valor_atual_mercado), 2) AS aum,
       ROUND(SUM(lucro_prejuizo_reais), 2) AS resultado_investimentos,
       ROUND((SUM(valor_atual_mercado) / NULLIF(SUM(valor_aplicado_inicial), 0) - 1) * 100, 2) AS rentabilidade_pct,
       ROUND(SUM(valor_atual_mercado) - SUM(valor_aplicado_inicial) - SUM(lucro_prejuizo_reais), 2) AS diferenca_resultado
FROM Fato_Custodia;
-- Referência: 40.303 posições; 4.751 clientes com posições; 249 sem posições;
-- capital R$ 4.891.410.597,02; AUM R$ 6.120.736.333,45;
-- resultado R$ 1.229.325.736,43; rentabilidade 25,13%; diferença R$ 0,00.

-- 6. Profiling: distribuição por segmento e ticket médio por cliente com posições.
-- Dividir pelo número de clientes distintos evita ponderar pelo número de ativos.
SELECT c.segmento_cliente,
       COUNT(DISTINCT f.id_cliente) AS qtd_clientes,
       ROUND(SUM(f.valor_atual_mercado), 2) AS aum_segmento,
       ROUND(SUM(f.valor_atual_mercado) / NULLIF(COUNT(DISTINCT f.id_cliente), 0), 2) AS ticket_medio_cliente,
       ROUND(SUM(f.valor_atual_mercado) * 100.0 /
           NULLIF((SELECT SUM(valor_atual_mercado) FROM Fato_Custodia), 0), 2) AS pct_aum_total
FROM Fato_Custodia f
JOIN Dim_Clientes c ON f.id_cliente = c.id_cliente
GROUP BY c.segmento_cliente
ORDER BY aum_segmento DESC;

-- 7. Research: pesos em fator decimal; esperado 100% por perfil.
-- Renda fixa esperada: Conservador 100%, Moderado 65%, Arrojado 45%.
SELECT perfil_risco,
       ROUND(100.0 * (alvo_rf_pos_pct + alvo_rf_ipca_pct + alvo_fi_infra_pct), 2) AS renda_fixa_pct,
       ROUND(100.0 * (alvo_rf_pos_pct + alvo_rf_ipca_pct + alvo_fi_infra_pct
           + alvo_fiis_pct + alvo_acoes_br_pct + alvo_internacional_pct
           + alvo_multimercados_pct + alvo_alternativos_pct), 2) AS total_pesos_pct
FROM Dim_Research;

-- Conferir também a carteira de ativos de referência.
SELECT perfil_risco, ROUND(SUM(peso_referencia_pct) * 100.0, 2) AS total_pesos_pct
FROM Dim_Research_Ativos
GROUP BY perfil_risco;
