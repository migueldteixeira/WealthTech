DROP VIEW IF EXISTS vw_stg_crm_compliance;

CREATE VIEW vw_stg_crm_compliance AS
WITH custodia_por_classe AS (
    SELECT
        id_cliente,
        classe_ativo,
        CAST(SUM(valor_atual_mercado) AS REAL) AS valor_classe    
    FROM 
        Fato_Custodia
    GROUP BY
        id_cliente,
        classe_ativo
),

custodia_consolidada AS (
    SELECT
        id_cliente,
        CAST(SUM(valor_classe) AS REAL) AS patrimonio_total,
        CAST(MAX(valor_classe) AS REAL) AS maior_valor_classe,
        CAST(MAX(valor_classe) AS REAL) / NULLIF(SUM(valor_classe), 0) AS pct_maior_concentracao,
        
        -- Bloco Renda Fixa / Liquidez / Caixa (Força REAL)
        CAST(
            SUM(CASE
                WHEN classe_ativo IN (
                    'Tesouro_Direto', 'Renda_Fixa_Bancaria', 'Renda_Fixa_Isenta',
                    'Conta_Corrente', 'Fundos_Renda_Fixa', 'Credito_Privado',
                    'FI_Infra'
                ) THEN valor_classe
                ELSE 0
            END)
        AS REAL) AS valor_renda_fixa_caixa,
        
        -- Bloco Renda Variável / Risco / Volatilidade (Força REAL)
        CAST(
            SUM(CASE
                WHEN classe_ativo IN (
                    'Acoes_B3', 'BDRs', 'ETFs', 'Fundos_Acoes', 
                    'Fundos_Internacionais', 'Fundos_Alternativos', 
                    'FIIs', 'Fundos_Multimercado'
                ) THEN valor_classe
                ELSE 0
            END)
        AS REAL) AS valor_renda_variavel_risco
    FROM
        custodia_por_classe
    GROUP BY
        id_cliente
)

SELECT
    dc.id_cliente,
    dc.nome_cliente,
    dc.perfil_risco,
    dc.dt_ultimo_suitability,
    dc.suitability_vencido,
    
    -- Valores Financeiros e Concentração (Força REAL)
    CAST(COALESCE(cc.patrimonio_total, 0) AS REAL) AS valor_patrimonio_atual,
    CAST(ROUND(COALESCE(cc.pct_maior_concentracao, 0), 4) AS REAL) AS pct_maior_concentracao,
    
    -- 1. Flag Suitability Vencido (Força INTEGER)
    CAST(
        CASE
            WHEN dc.suitability_vencido = 1
              OR dc.dt_ultimo_suitability IS NULL
              OR (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_suitability)) > 730 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_suitability_vencido,
    
    -- 2. Flag Concentração Excessiva (Força INTEGER)
    CAST(
        CASE
            WHEN COALESCE(cc.pct_maior_concentracao, 0) > 0.70 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_concentracao,
    
    -- 3. Flag Desenquadramento Conservador (Força INTEGER)
    CAST(
        CASE
            WHEN dc.perfil_risco = 'Conservador'
             AND COALESCE(cc.valor_renda_variavel_risco, 0) > 0 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_desenquadramento_conservador,
    
    -- 4. Flag Subaproveitamento Arrojado (Força INTEGER)
    CAST(
        CASE 
            WHEN dc.perfil_risco = 'Arrojado'
             AND (COALESCE(cc.valor_renda_fixa_caixa, 0) / NULLIF(cc.patrimonio_total, 0)) > 0.70 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_subalocacao_arrojado,
    
    -- 5. Score Total CRM Compliance (Força INTEGER)
    CAST(
        (
            CASE WHEN dc.suitability_vencido = 1 OR dc.dt_ultimo_suitability IS NULL OR (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_suitability)) > 730 THEN 1 ELSE 0 END +
            CASE WHEN COALESCE(cc.pct_maior_concentracao, 0) > 0.70 THEN 1 ELSE 0 END +
            CASE WHEN dc.perfil_risco = 'Conservador' AND COALESCE(cc.valor_renda_variavel_risco, 0) > 0 THEN 1 ELSE 0 END +
            CASE WHEN dc.perfil_risco = 'Arrojado' AND (COALESCE(cc.valor_renda_fixa_caixa, 0) / NULLIF(cc.patrimonio_total, 0)) > 0.70 THEN 1 ELSE 0 END
        )
    AS INTEGER) AS score_total_crm_compliance

FROM
    Dim_Clientes dc
LEFT JOIN
    custodia_consolidada cc ON dc.id_cliente = cc.id_cliente;