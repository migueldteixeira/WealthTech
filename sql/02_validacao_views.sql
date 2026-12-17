-- WealthTech | 02 - Validação das views analíticas
-- SQLite | Executar após a criação das 16 views oficiais, antes do refresh do BI.
-- Consultas somente de leitura; não criam objetos nem alteram dados.

-- 1. Catálogo: esperado 16 views oficiais.
SELECT COUNT(*) AS total_views FROM sqlite_master WHERE type = 'view';
SELECT name AS nome_view FROM sqlite_master WHERE type = 'view' ORDER BY name;

-- 2. Reconciliação do histórico no fechamento da custódia.
-- Referência: diferença de -R$ 0,31 (arredondamento por posição).
-- Tolerância de R$ 1,00 adotada para esta base de portfólio, não regra contábil geral.
WITH atual AS (
    SELECT COUNT(*) AS posicoes, 
    SUM(valor_atual_mercado) AS aum 
    FROM Fato_Custodia
), 
historico AS (
    SELECT COUNT(*) AS posicoes, 
    SUM(valor_patrimonio_atualizado) AS aum
    FROM vw_patrimonio_historico 
    WHERE data_historico = '2026-09-30'
)
SELECT 
    atual.posicoes AS posicoes_custodia, 
    historico.posicoes AS posicoes_historico,
       ROUND(atual.aum, 2) AS aum_custodia, 
       ROUND(historico.aum, 2) AS aum_historico,
       ROUND(historico.aum - atual.aum, 2) AS diferenca_aum,
       CASE 
        WHEN atual.posicoes = historico.posicoes AND atual.posicoes > 0
                  AND ABS(historico.aum - atual.aum) <= 1.00
        THEN 'OK' ELSE 'REVISAR' END AS status
FROM atual CROSS JOIN historico;

-- 3. Resultado dos investimentos: conferir capital, AUM e PnL com a fato.
-- Esperado: diferenças de R$ 0,00; resultado de R$ 1.229.325.736,43.
WITH origem AS (
    SELECT 
        SUM(valor_aplicado_inicial) AS capital, 
        SUM(valor_atual_mercado) AS aum,
        SUM(lucro_prejuizo_reais) AS resultado 
    FROM Fato_Custodia
), 
consolidado AS (
    SELECT 
        SUM(total_aplicado) AS capital, 
        SUM(total_atual_mercado) AS aum,
        SUM(resultado_financeiro) AS resultado 
    FROM vw_resultado_cliente
)
SELECT 
    ROUND(consolidado.capital, 2) AS capital_aplicado,
    ROUND(consolidado.aum, 2) AS aum,
    ROUND(consolidado.resultado, 2) AS resultado_investimentos,
    ROUND(consolidado.capital - origem.capital, 2) AS diferenca_capital,
    ROUND(consolidado.aum - origem.aum, 2) AS diferenca_aum,
    ROUND(consolidado.resultado - origem.resultado, 2) AS diferenca_resultado
FROM 
origem CROSS JOIN consolidado;

-- 4. Research: conferir alvos efetivamente entregues ao BI.
-- Esperado: 100%, 65% e 45% de RF; total de 100% por perfil.
SELECT 
    DISTINCT perfil_risco,
    ROUND(alvo_rf_total_pct * 100.0, 2) AS renda_fixa_pct,
    ROUND((alvo_rf_total_pct + alvo_fiis_pct + alvo_acoes_br_pct + alvo_internacional_pct
        + alvo_multimercados_pct + alvo_alternativos_pct) * 100.0, 2) AS total_pesos_pct
FROM 
    vw_stg_crm_research_rebalanceamento;

-- 5. NPS: preservar todas as respostas válidas da origem.
-- Referência: 2.482 respostas, 2.019 respondentes, NPS 39,81; 0 inválidas.
SELECT 
    COUNT(*) AS respostas,
    COUNT(DISTINCT id_cliente) AS respondentes,

    SUM(
        CASE 
            WHEN nota_nps IS NULL 
                OR nota_nps NOT BETWEEN 0 AND 10
                OR nota_nps <> CAST(nota_nps AS INTEGER)
            THEN 1 
            ELSE 0 
        END
    ) AS notas_invalidas,

    ROUND(
        100.0 * (
            SUM(
                CASE 
                    WHEN nota_nps BETWEEN 9 AND 10
                    THEN 1 
                    ELSE 0 
                END
            )
            -
            SUM(
                CASE 
                    WHEN nota_nps BETWEEN 0 AND 6
                    THEN 1 
                    ELSE 0 
                END
            )
        ) /
        NULLIF(
            SUM(
                CASE 
                    WHEN nota_nps BETWEEN 0 AND 10
                    THEN 1 
                    ELSE 0 
                END
            ), 
            0
        ), 
        2
    ) AS nps,

    COUNT(*) - (
        SELECT COUNT(*) 
        FROM Fato_NPS
    ) AS diferenca_respostas

FROM vw_nps_assessor;

-- 6. Indicadores de referência: receita estimada, elegibilidade e Share of Wallet.
-- Receita estimada total: R$ 24,60 mi; elegíveis: 1.262; Open Finance: 1.967.
SELECT 
    modalidade_receita,
    COUNT(DISTINCT id_cliente) AS clientes,
    ROUND(SUM(patrimonio_alocado), 2) AS aum,
    ROUND(SUM(receita_anual_estimada), 2) AS receita_anual_estimada
FROM 
    vw_receitas_fee_base 
GROUP BY 
    modalidade_receita;

SELECT 
    COUNT(*) AS clientes_elegiveis, 
    ROUND(SUM(valor_patrimonio_atual), 2) AS aum_elegivel
FROM 
    vw_stg_crm_relacionamento 
WHERE flag_termo_cvm = 1;

SELECT 
    COUNT(*) AS clientes_open_finance,
    ROUND(SUM(aum_interno), 2) AS aum_interno,
    ROUND(SUM(aum_externo), 2) AS aum_externo,
    ROUND(100.0 * SUM(aum_interno) / NULLIF(SUM(aum_total_estimado), 0), 2) AS share_of_wallet_pct
FROM 
    vw_share_of_wallet;

-- 7. DRE e performance comercial: totais anuais para comparação com o BI.
-- AUM é estoque; não somar saldos mensais. Meta é referente à receita de campanha.
SELECT 
    SUBSTR(mes_referencia, 1, 4) AS ano, 
    COUNT(*) AS meses,
    ROUND(SUM(receita_bruta_total), 2) AS receita_bruta,
    ROUND(SUM(receita_liquida), 2) AS receita_liquida,
    ROUND(SUM(ebitda), 2) AS ebitda, 
    ROUND(SUM(lucro_liquido), 2) AS lucro_liquido
FROM 
    vw_dre_gerencial_mensal 
GROUP BY 
    ano 
ORDER BY 
    ano;

SELECT 
    SUBSTR(mes_referencia, 1, 4) AS ano,
    ROUND(SUM(receita_bruta_gerada), 2) AS receita_comercial,
    ROUND(SUM(receita_campanha), 2) AS receita_campanha,
    ROUND(SUM(meta_receita_mensal), 2) AS meta_campanha,
    ROUND(100.0 * SUM(receita_campanha) / NULLIF(SUM(meta_receita_mensal), 0), 2) AS atingimento_pct
FROM 
    vw_performance_comercial 
GROUP BY 
    ano 
ORDER BY 
    ano;

-- 8. CRM: uma linha por cliente; totais e distribuição dos quadrantes.
-- Referência: 5.000 linhas e clientes únicos; Ataque 30,87; Defesa 11,43;
-- 1.860 clientes críticos e 2.185 ocorrências.
SELECT 
    COUNT(*) AS total_linhas, 
    COUNT(DISTINCT id_cliente) AS clientes_unicos,
    (SELECT COUNT(*) FROM Dim_Clientes) AS clientes_cadastrados,
    ROUND(AVG(score_ataque_total), 2) AS media_ataque,
    ROUND(AVG(score_defesa_total), 2) AS media_defesa,
    SUM(CASE 
            WHEN qtd_alertas_criticos > 0 
            THEN 1 
            ELSE 0 
            END
        ) AS clientes_criticos,
    SUM(qtd_alertas_criticos) AS ocorrencias_criticas
FROM 
    vw_crm_score_global;

-- Limites dos quadrantes utilizados no Power BI.
-- Referência: Acompanhamento 2.508; Crescimento 1.429; Retenção 874; Prioridade Dupla 189.
SELECT 
    CASE 
        WHEN score_ataque_total >= 40 AND score_defesa_total >= 20 THEN 'Prioridade Dupla'
        WHEN score_defesa_total >= 20 THEN 'Retenção'
        WHEN score_ataque_total >= 40 THEN 'Crescimento'
        ELSE 'Acompanhamento' 
        END AS quadrante,
    COUNT(*) AS total_clientes
FROM 
    vw_crm_score_global 
GROUP BY 
    quadrante 
ORDER BY 
    quadrante;

-- 9. CRM: reconciliar pesos, bônus e alertas por cliente com os gatilhos ativos.
-- Esperado: 0 nas três contagens. Críticos são contados, não somados como pontos.
WITH gatilhos AS (
    SELECT id_cliente,
           SUM(CASE WHEN categoria_score = 'Ataque' THEN pontos ELSE 0 END) AS ataque,
           SUM(CASE WHEN categoria_score = 'Defesa' THEN pontos ELSE 0 END) AS defesa,
           SUM(CASE WHEN categoria_score = 'Crítico' THEN 1 ELSE 0 END) AS criticos
    FROM 
        vw_crm_detalhamento_gatilhos GROUP BY id_cliente
)
SELECT 
    SUM(CASE WHEN s.score_ataque_total IS NOT COALESCE(g.ataque, 0) THEN 1 ELSE 0 END) AS divergencias_ataque,
    SUM(CASE WHEN s.score_defesa_total IS NOT COALESCE(g.defesa, 0) THEN 1 ELSE 0 END) AS divergencias_defesa,
    SUM(CASE WHEN s.qtd_alertas_criticos IS NOT COALESCE(g.criticos, 0) THEN 1 ELSE 0 END) AS divergencias_criticos
FROM 
    vw_crm_score_global s 
LEFT JOIN 
    gatilhos g ON s.id_cliente = g.id_cliente;

-- Chave lógica dos gatilhos: esperado nenhuma linha.
SELECT 
    id_cliente, 
    categoria_score, 
    codigo_gatilho, 
    COUNT(*) AS repeticoes
FROM 
    vw_crm_detalhamento_gatilhos
GROUP BY 
    id_cliente, 
    categoria_score, 
    codigo_gatilho HAVING COUNT(*) > 1;
