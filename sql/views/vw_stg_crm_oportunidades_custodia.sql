DROP VIEW IF EXISTS vw_stg_crm_oportunidades_custodia;

CREATE VIEW vw_stg_crm_oportunidades_custodia AS
WITH analise_fgc_por_emissor AS (
    -- 1. Renda Fixa Bancária por CLIENTE + EMISSOR (Teto FGC de R$ 250k)
    SELECT
        fc.id_cliente,
        dp.emissor,
        CAST(SUM(fc.valor_atual_mercado) AS REAL) AS valor_rf_emissor
    FROM
        Fato_Custodia fc
    LEFT JOIN
        Dim_Produtos dp ON fc.id_produto = dp.id_produto
    WHERE
        dp.classe_ativo IN ('Renda_Fixa_Bancaria', 'Renda_Fixa_Isenta')
    GROUP BY
        fc.id_cliente,
        dp.emissor
),

consolidado_fgc_cliente AS (
    -- 2. Consolidação FGC por cliente
    SELECT
        id_cliente,
        CAST(SUM(valor_rf_emissor) AS REAL) AS valor_rf_bancaria_total,
        CAST(MAX(CASE WHEN valor_rf_emissor > 250000 THEN 1 ELSE 0 END) AS INTEGER) AS flag_estouro_fgc
    FROM
        analise_fgc_por_emissor
    GROUP BY
        id_cliente
),

analise_posicoes_custodia AS (
    -- 3. Posições de custódia e gatilhos de oportunidade
    SELECT
        fc.id_cliente,
        CAST(SUM(fc.valor_atual_mercado) AS REAL) AS patrimonio_total,
        
        -- Saldo em Conta Corrente
        CAST(SUM(CASE WHEN dp.classe_ativo = 'Conta_Corrente' THEN fc.valor_atual_mercado ELSE 0 END) AS REAL) AS saldo_conta_corrente,
        
        -- Vencimentos Próximos (1 a 60 dias)
        CAST(
            MAX(
                CASE
                    WHEN dp.classe_ativo IN ('Tesouro_Direto', 'Credito_Privado', 'Renda_Fixa_Bancaria', 'Renda_Fixa_Isenta')
                         AND CAST(JULIANDAY(fc.data_vencimento) - JULIANDAY('2026-09-30') AS INTEGER) BETWEEN 1 AND 60
                    THEN 1 ELSE 0
                END
            )
        AS INTEGER) AS flag_vencimento_proximo,
        
        -- Marcação a Mercado: Ágio >= +10% (Sintaxe da subtração corrigida)
        CAST(
            MAX(
                CASE
                    WHEN dp.classe_ativo IN ('Tesouro_Direto', 'Renda_Fixa_Isenta', 'Credito_Privado', 'Renda_Fixa_Bancaria')
                         AND dp.indexador IN ('IPCA', 'PRE')
                         AND fc.valor_investido_curva > 0
                         AND ((fc.valor_atual_mercado - fc.valor_investido_curva) / fc.valor_investido_curva) >= 0.10
                    THEN 1 ELSE 0
                END
            )
        AS INTEGER) AS flag_ganho_mtm,
        
        -- Marcação a Mercado: Deságio <= -10% (Sintaxe da subtração corrigida)
        CAST(
            MAX(
                CASE
                    WHEN dp.classe_ativo IN ('Tesouro_Direto', 'Renda_Fixa_Isenta', 'Credito_Privado', 'Renda_Fixa_Bancaria')
                         AND dp.indexador IN ('IPCA', 'PRE')
                         AND fc.valor_investido_curva > 0
                         AND ((fc.valor_atual_mercado - fc.valor_investido_curva) / fc.valor_investido_curva) <= -0.10
                    THEN 1 ELSE 0
                END
            )
        AS INTEGER) AS flag_desagio_mtm,
        
        -- Tributação Inteligente (15% IR)
        CAST(
            MAX(
                CASE
                    WHEN fc.aliquota_ir_estimada = 0.15 
                         AND dp.classe_ativo IN ('Tesouro_Direto', 'Credito_Privado', 'Renda_Fixa_Bancaria', 'Fundos_Multimercado', 'Fundos_Renda_Fixa')
                         AND (
                             dp.indexador IN ('SELIC', 'CDI') 
                             OR dp.classe_ativo IN ('Fundos_Multimercado', 'Fundos_Renda_Fixa')
                             OR (dp.indexador IN ('IPCA', 'PRE') AND fc.valor_atual_mercado >= fc.valor_investido_curva)
                         )
                    THEN 1 ELSE 0
                END
            )
        AS INTEGER) AS flag_ir_minimo_15,

        -- Pós-Fixado Relevante (>= R$ 20k)
        CAST(
            MAX(
                CASE
                    WHEN dp.indexador IN ('SELIC', 'CDI')
                         AND dp.classe_ativo IN ('Renda_Fixa_Bancaria', 'Tesouro_Direto', 'Fundos_Renda_Fixa')
                         AND fc.valor_atual_mercado >= 20000
                    THEN 1 ELSE 0
                END
            )
        AS INTEGER) AS flag_pos_liquido_relevante
        
    FROM
        Fato_Custodia fc
    LEFT JOIN
        Dim_Produtos dp ON fc.id_produto = dp.id_produto
    GROUP BY
        fc.id_cliente
)

SELECT
    dc.id_cliente,
    dc.nome_cliente,
    
    -- Valores consolidados (Força REAL)
    CAST(COALESCE(apc.patrimonio_total, 0) AS REAL) AS patrimonio_total,
    CAST(COALESCE(apc.saldo_conta_corrente, 0) AS REAL) AS saldo_conta_corrente,
    CAST(COALESCE(cfgc.valor_rf_bancaria_total, 0) AS REAL) AS valor_rf_bancaria_total,
    
    -- Cliente sem nenhuma posicao de custodia (ativacao comercial)
    CAST(CASE WHEN apc.id_cliente IS NULL THEN 1 ELSE 0 END AS INTEGER) AS flag_conta_sem_custodia,

    -- 1. Flags Booleanas Puras (Força INTEGER)
    CAST(COALESCE(apc.flag_vencimento_proximo, 0) AS INTEGER) AS flag_vencimento_proximo,
    CAST(COALESCE(cfgc.flag_estouro_fgc, 0) AS INTEGER) AS flag_estouro_fgc,
    
    CAST(
        CASE 
            WHEN COALESCE(apc.saldo_conta_corrente, 0) > 10000 
              OR (COALESCE(apc.patrimonio_total, 0) > 0 AND (COALESCE(apc.saldo_conta_corrente, 0) / apc.patrimonio_total) > 0.05) 
            THEN 1 ELSE 0 
        END
    AS INTEGER) AS flag_liquidez_ociosa,

    CAST(
        CASE 
            WHEN COALESCE(apc.saldo_conta_corrente, 0) < 0 
             AND COALESCE(apc.saldo_conta_corrente, 0) >= -1000 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_saldo_negativo_leve,

    CAST(
        CASE 
            WHEN COALESCE(apc.saldo_conta_corrente, 0) < -1000 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_saldo_negativo_critico,

    CAST(COALESCE(apc.flag_ganho_mtm, 0) AS INTEGER) AS flag_ganho_mtm,
    CAST(COALESCE(apc.flag_desagio_mtm, 0) AS INTEGER) AS flag_desagio_mtm,
    CAST(COALESCE(apc.flag_ir_minimo_15, 0) AS INTEGER) AS flag_ir_minimo_15,
    CAST(COALESCE(apc.flag_pos_liquido_relevante, 0) AS INTEGER) AS flag_pos_liquido_relevante,

    -- 2. Score Total Consolidado do Módulo (Força INTEGER)
    CAST(
        (
            COALESCE(apc.flag_vencimento_proximo, 0) +
            COALESCE(cfgc.flag_estouro_fgc, 0) +
            CASE 
                WHEN COALESCE(apc.saldo_conta_corrente, 0) > 10000 
                  OR (COALESCE(apc.patrimonio_total, 0) > 0 AND (COALESCE(apc.saldo_conta_corrente, 0) / apc.patrimonio_total) > 0.05) 
                THEN 1 ELSE 0 
            END +
            CASE 
                WHEN COALESCE(apc.saldo_conta_corrente, 0) < 0 AND COALESCE(apc.saldo_conta_corrente, 0) >= -1000 THEN 1 ELSE 0 
            END +
            COALESCE(apc.flag_ganho_mtm, 0) +
            COALESCE(apc.flag_desagio_mtm, 0) +
            COALESCE(apc.flag_ir_minimo_15, 0) +
            COALESCE(apc.flag_pos_liquido_relevante, 0)
        )
    AS INTEGER) AS score_total_crm_oportunidades_custodia

FROM
    Dim_Clientes dc
LEFT JOIN
    analise_posicoes_custodia apc ON dc.id_cliente = apc.id_cliente
LEFT JOIN
    consolidado_fgc_cliente cfgc ON dc.id_cliente = cfgc.id_cliente;