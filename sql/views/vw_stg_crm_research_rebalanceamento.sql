DROP VIEW IF EXISTS vw_stg_crm_research_rebalanceamento;

CREATE VIEW vw_stg_crm_research_rebalanceamento AS
WITH custodia_macro_classes AS (
    SELECT
        id_cliente,
        CASE
            -- Bloco Consolidado de Renda Fixa / Liquidez / Preservação
            WHEN classe_ativo IN (
                'Renda_Fixa_Bancaria', 'Fundos_Renda_Fixa', 'Conta_Corrente', 
                'Tesouro_Direto', 'Renda_Fixa_Isenta', 'Credito_Privado', 'FI_Infra'
            ) THEN 'rf_total'
            
            -- Classes de Renda Variável e Estruturados
            WHEN classe_ativo = 'FIIs' THEN 'fiis'
            WHEN classe_ativo IN ('Acoes_B3', 'Fundos_Acoes', 'ETFs') THEN 'acoes_br'
            WHEN classe_ativo IN ('BDRs', 'Fundos_Internacionais') THEN 'internacional'
            WHEN classe_ativo = 'Fundos_Multimercado' THEN 'multimercados'
            WHEN classe_ativo = 'Fundos_Alternativos' THEN 'alternativos'
            ELSE 'rf_total'
        END AS macro_classe,
        CAST(SUM(valor_atual_mercado) AS REAL) AS valor_macro
    FROM
        Fato_Custodia
    WHERE
        classe_ativo != 'Open_Finance_Externo'
    GROUP BY
        id_cliente,
        macro_classe
),

alocacao_real_cliente AS (
    SELECT
        id_cliente,
        CAST(SUM(valor_macro) AS REAL) AS patrimonio_total,
        CAST(SUM(CASE WHEN macro_classe = 'rf_total' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_rf_total_real,
        CAST(SUM(CASE WHEN macro_classe = 'fiis' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_fiis_real,
        CAST(SUM(CASE WHEN macro_classe = 'acoes_br' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_acoes_br_real,
        CAST(SUM(CASE WHEN macro_classe = 'internacional' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_internacional_real,
        CAST(SUM(CASE WHEN macro_classe = 'multimercados' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_multimercados_real,
        CAST(SUM(CASE WHEN macro_classe = 'alternativos' THEN valor_macro ELSE 0 END) AS REAL) / NULLIF(SUM(valor_macro), 0) AS pct_alternativos_real
    FROM
        custodia_macro_classes
    GROUP BY
        id_cliente
),

calculo_desvio_consolidado AS (
    SELECT
        dc.id_cliente,
        dc.nome_cliente,
        dc.perfil_risco,
        CAST(COALESCE(arc.patrimonio_total, 0) AS REAL) AS patrimonio_total,
        
        -- 1. Renda Fixa Total (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_rf_total_real, 0), 4) AS REAL) AS pct_rf_total_real,
        CAST((COALESCE(dr.alvo_rf_pos_pct, 0) + COALESCE(dr.alvo_rf_ipca_pct, 0) + COALESCE(dr.alvo_fi_infra_pct, 0)) AS REAL) AS alvo_rf_total_pct,
        CAST(ROUND(COALESCE(arc.pct_rf_total_real, 0) - (COALESCE(dr.alvo_rf_pos_pct, 0) + COALESCE(dr.alvo_rf_ipca_pct, 0) + COALESCE(dr.alvo_fi_infra_pct, 0)), 4) AS REAL) AS desvio_rf_total,
        
        -- 2. FIIs (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_fiis_real, 0), 4) AS REAL) AS pct_fiis_real,
        CAST(COALESCE(dr.alvo_fiis_pct, 0) AS REAL) AS alvo_fiis_pct,
        CAST(ROUND(COALESCE(arc.pct_fiis_real, 0) - COALESCE(dr.alvo_fiis_pct, 0), 4) AS REAL) AS desvio_fiis_total,
        
        -- 3. Ações BR (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_acoes_br_real, 0), 4) AS REAL) AS pct_acoes_br_real,
        CAST(COALESCE(dr.alvo_acoes_br_pct, 0) AS REAL) AS alvo_acoes_br_pct,
        CAST(ROUND(COALESCE(arc.pct_acoes_br_real, 0) - COALESCE(dr.alvo_acoes_br_pct, 0), 4) AS REAL) AS desvio_acoes_total,
        
        -- 4. Internacional (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_internacional_real, 0), 4) AS REAL) AS pct_internacional_real,
        CAST(COALESCE(dr.alvo_internacional_pct, 0) AS REAL) AS alvo_internacional_pct,
        CAST(ROUND(COALESCE(arc.pct_internacional_real, 0) - COALESCE(dr.alvo_internacional_pct, 0), 4) AS REAL) AS desvio_internacional_total,
        
        -- 5. Multimercados (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_multimercados_real, 0), 4) AS REAL) AS pct_multimercados_real,
        CAST(COALESCE(dr.alvo_multimercados_pct, 0) AS REAL) AS alvo_multimercados_pct,
        CAST(ROUND(COALESCE(arc.pct_multimercados_real, 0) - COALESCE(dr.alvo_multimercados_pct, 0), 4) AS REAL) AS desvio_multimercados_total,
        
        -- 6. Alternativos (Real vs Alvo vs Desvio - Força REAL)
        CAST(ROUND(COALESCE(arc.pct_alternativos_real, 0), 4) AS REAL) AS pct_alternativos_real,
        CAST(COALESCE(dr.alvo_alternativos_pct, 0) AS REAL) AS alvo_alternativos_pct,
        CAST(ROUND(COALESCE(arc.pct_alternativos_real, 0) - COALESCE(dr.alvo_alternativos_pct, 0), 4) AS REAL) AS desvio_alternativos_total,
        
        -- 7. Desvio Total Acumulado (Força REAL)
        CAST(
            ROUND(
                (
                    ABS(COALESCE(arc.pct_rf_total_real, 0) - (COALESCE(dr.alvo_rf_pos_pct, 0) + COALESCE(dr.alvo_rf_ipca_pct, 0) + COALESCE(dr.alvo_fi_infra_pct, 0))) +
                    ABS(COALESCE(arc.pct_fiis_real, 0) - COALESCE(dr.alvo_fiis_pct, 0)) +
                    ABS(COALESCE(arc.pct_acoes_br_real, 0) - COALESCE(dr.alvo_acoes_br_pct, 0)) +
                    ABS(COALESCE(arc.pct_internacional_real, 0) - COALESCE(dr.alvo_internacional_pct, 0)) +
                    ABS(COALESCE(arc.pct_multimercados_real, 0) - COALESCE(dr.alvo_multimercados_pct, 0)) +
                    ABS(COALESCE(arc.pct_alternativos_real, 0) - COALESCE(dr.alvo_alternativos_pct, 0))
                ) / 2.0,
                4
            )
        AS REAL) AS desvio_total_acumulado

    FROM
        Dim_Clientes dc
    LEFT JOIN
        alocacao_real_cliente arc ON dc.id_cliente = arc.id_cliente
    LEFT JOIN
        Dim_Research dr ON dc.perfil_risco = dr.perfil_risco
)

SELECT
    id_cliente,
    nome_cliente,
    perfil_risco,
    patrimonio_total,
    pct_rf_total_real,
    alvo_rf_total_pct,
    desvio_rf_total,
    pct_fiis_real,
    alvo_fiis_pct,
    desvio_fiis_total,
    pct_acoes_br_real,
    alvo_acoes_br_pct,
    desvio_acoes_total,
    pct_internacional_real,
    alvo_internacional_pct,
    desvio_internacional_total,
    pct_multimercados_real,
    alvo_multimercados_pct,
    desvio_multimercados_total,
    pct_alternativos_real,
    alvo_alternativos_pct,
    desvio_alternativos_total,
    desvio_total_acumulado,
    
    -- 1. Flag Desvio Conservador (Força INTEGER)
    CAST(
        CASE
            WHEN cdc.patrimonio_total > 0 
             AND cdc.perfil_risco = 'Conservador' 
             AND cdc.desvio_total_acumulado > 0.15 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_desvio_conservador,
    
    -- 2. Flag Desvio Moderado / Arrojado (Força INTEGER)
    CAST(
        CASE
            WHEN cdc.patrimonio_total > 0 AND (
                (cdc.perfil_risco = 'Moderado' AND cdc.desvio_total_acumulado > 0.25) OR
                (cdc.perfil_risco = 'Arrojado' AND cdc.desvio_total_acumulado > 0.35)
            ) THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_desvio_moderado_arrojado,
    
    -- 3. Indicador de Rebalanceamento Ativo no Módulo (Força INTEGER)
    CAST(
        CASE
            WHEN cdc.patrimonio_total > 0 AND (
                (cdc.perfil_risco = 'Conservador' AND cdc.desvio_total_acumulado > 0.15) OR
                (cdc.perfil_risco = 'Moderado' AND cdc.desvio_total_acumulado > 0.25) OR
                (cdc.perfil_risco = 'Arrojado' AND cdc.desvio_total_acumulado > 0.35)
            ) THEN 1
            ELSE 0
        END
    AS INTEGER) AS score_total_crm_research

FROM
    calculo_desvio_consolidado cdc;