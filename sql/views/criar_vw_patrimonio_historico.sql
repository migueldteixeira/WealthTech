-- 1º COMANDO: Criação de Índices para Acelerar a View
CREATE INDEX IF NOT EXISTS idx_fhp_produto_data 
ON Fato_Historico_Precos(id_produto, data_historico);

CREATE INDEX IF NOT EXISTS idx_fc_produto_aplicacao 
ON Fato_Custodia(id_produto, data_aplicacao);

-- 2º COMANDO: Limpeza da View Antiga
DROP VIEW IF EXISTS vw_patrimonio_historico;

-- 3º COMANDO: Criação da View Completa e Tipada
CREATE VIEW vw_patrimonio_historico AS 

WITH datas_historicas AS (
    SELECT DISTINCT data_historico 
    FROM Fato_Historico_Precos 
    WHERE data_historico IS NOT NULL
),
posicoes_expandidas AS (
    SELECT
        CAST(fc.id_custodia AS INTEGER)             AS id_custodia,
        CAST(fc.id_cliente AS INTEGER)              AS id_cliente,
        CAST(fc.id_produto AS INTEGER)              AS id_produto,
        fc.data_aplicacao,
        fc.data_vencimento,
        CAST(fc.valor_aplicado_inicial AS REAL)    AS valor_aplicado_inicial,
        CAST(fc.valor_investido_curva AS REAL)     AS valor_investido_curva,
        CAST(fc.valor_atual_mercado AS REAL)        AS valor_atual_mercado,
        dh.data_historico,
        
        -- BARRA DE PROGRESSO TEMPORAL DA RENDA FIXA (0.0 a 1.0)
        CAST(
            CASE
                WHEN CAST(JULIANDAY('2026-09-30') - JULIANDAY(fc.data_aplicacao) AS REAL) <= 0 THEN 1.0
                WHEN JULIANDAY(dh.data_historico) < JULIANDAY(fc.data_aplicacao) THEN 0.0
                ELSE (JULIANDAY(dh.data_historico) - JULIANDAY(fc.data_aplicacao)) / 
                     (JULIANDAY('2026-09-30') - JULIANDAY(fc.data_aplicacao))
            END
        AS REAL) AS fator_curva
    FROM Fato_Custodia fc
    CROSS JOIN datas_historicas dh
    WHERE dh.data_historico >= fc.data_aplicacao 
),
primeiro_fechamento_compra AS (
    SELECT 
        CAST(fc.id_custodia AS INTEGER)             AS id_custodia,
        CAST(fhp.preco_fechamento AS REAL)          AS preco_compra_referencia
    FROM Fato_Custodia fc
    LEFT JOIN Fato_Historico_Precos fhp 
        ON fc.id_produto = fhp.id_produto
        AND fhp.data_historico = (
            SELECT MIN(fhp_sub.data_historico)
            FROM Fato_Historico_Precos fhp_sub
            WHERE fhp_sub.id_produto = fc.id_produto
              AND fhp_sub.data_historico >= fc.data_aplicacao
        )
)

SELECT
    pe.id_custodia,
    pe.id_cliente,
    pe.id_produto,
    dp.nome_produto,
    dp.classe_ativo,
    dp.setor,
    CAST(dp.nivel_risco AS INTEGER)                 AS nivel_risco,
    pe.valor_aplicado_inicial,
    pe.data_aplicacao,
    pe.data_historico,
    
    -- PREÇO MES ATUAL (Híbrido - RV vs RF Interpolada)
    CAST(
        COALESCE(
            fhp.preco_fechamento,
            ROUND(pe.valor_aplicado_inicial + (pe.valor_atual_mercado - pe.valor_aplicado_inicial) * pe.fator_curva, 4)
        )
    AS REAL) AS preco_mes_atual,
    
    -- PREÇO DATA COMPRA (Híbrido)
    CAST(
        COALESCE(
            pfc.preco_compra_referencia,
            pe.valor_aplicado_inicial
        )
    AS REAL) AS preco_data_compra,
    
    -- RENTABILIDADE PERCENTUAL ACUMULADA (%)
    CAST(
        CASE
            WHEN fhp.preco_fechamento IS NOT NULL AND pfc.preco_compra_referencia IS NOT NULL THEN
                ROUND(((fhp.preco_fechamento / pfc.preco_compra_referencia) - 1) * 100, 2)
            ELSE 
                ROUND((((pe.valor_aplicado_inicial + (pe.valor_atual_mercado - pe.valor_aplicado_inicial) * pe.fator_curva) / pe.valor_aplicado_inicial) - 1) * 100, 2)    
        END
    AS REAL) AS rentabilidade_pct,
    
    -- PATRIMÔNIO HISTÓRICO ATUALIZADO (RF + RV)
    CAST(
        CASE    
            WHEN pe.data_historico = '2026-09-30' THEN 
                ROUND(pe.valor_atual_mercado, 2)
                
            WHEN fhp.preco_fechamento IS NOT NULL AND pfc.preco_compra_referencia IS NOT NULL THEN
                ROUND(pe.valor_aplicado_inicial * (fhp.preco_fechamento / pfc.preco_compra_referencia), 2)
                
            ELSE
                ROUND(pe.valor_aplicado_inicial + (pe.valor_atual_mercado - pe.valor_aplicado_inicial) * pe.fator_curva, 2) 
        END
    AS REAL) AS valor_patrimonio_atualizado

FROM posicoes_expandidas pe

INNER JOIN Dim_Produtos dp 
    ON pe.id_produto = dp.id_produto

LEFT JOIN Fato_Historico_Precos fhp 
    ON pe.id_produto = fhp.id_produto 
   AND pe.data_historico = fhp.data_historico

LEFT JOIN primeiro_fechamento_compra pfc 
    ON pe.id_custodia = pfc.id_custodia;