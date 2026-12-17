DROP VIEW IF EXISTS vw_stg_crm_relacionamento;

CREATE VIEW vw_stg_crm_relacionamento AS
SELECT
    dc.id_cliente,
    dc.nome_cliente,
    dc.dt_nascimento,
    dc.dt_abertura_conta,
    dc.dt_ultimo_contato_assessor,
    dc.uf_cliente,
    dc.termo_cvm179_assinado,
    dc.codigo_assessor,
    dac.uf_base AS uf_assessor,
    
    -- Patrimônio Atual (Força REAL)
    CAST(COALESCE(c.patrimonio_total, 0) AS REAL) AS valor_patrimonio_atual,

    -- Cálculo de dias sem contato (Força INTEGER)
    CAST(JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_contato_assessor) AS INTEGER) AS dias_sem_contato,
    
    -- 1. Flags Granulares de Dias Sem Contato (Força INTEGER)
    CAST(CASE WHEN (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_contato_assessor)) > 180 THEN 1 ELSE 0 END AS INTEGER) AS flag_abandono_critico,
    CAST(CASE WHEN (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_contato_assessor)) BETWEEN 121 AND 180 THEN 1 ELSE 0 END AS INTEGER) AS flag_abandono_medio,
    CAST(CASE WHEN (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_contato_assessor)) BETWEEN 61 AND 120 THEN 1 ELSE 0 END AS INTEGER) AS flag_abandono_leve,
    
    -- 2. Flag Aniversários (Força INTEGER)
    CAST(
        CASE
            WHEN (STRFTIME('%m-%d', dc.dt_nascimento)) = STRFTIME('%m-%d', '2026-09-30')
              OR (STRFTIME('%m-%d', dc.dt_abertura_conta)) = STRFTIME('%m-%d', '2026-09-30') THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_aniversarios,
    
    -- 3. Flag Geolocalização (Força INTEGER)
    CAST(
        CASE
            WHEN dc.uf_cliente IS NOT NULL
             AND dac.uf_base IS NOT NULL
             AND dac.uf_base = dc.uf_cliente THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_geolocalizacao,
    
    -- 4. Flag Termo CVM 179 (Força INTEGER)
    CAST(
        CASE
            WHEN COALESCE(c.patrimonio_total, 0) >= 500000
             AND COALESCE(dc.termo_cvm179_assinado, 0) = 0 THEN 1
            ELSE 0      
        END
    AS INTEGER) AS flag_termo_cvm,

    -- 5. Score Total CRM Relacionamento (Força INTEGER)
    CAST(
        (
            CASE WHEN (JULIANDAY('2026-09-30') - JULIANDAY(dc.dt_ultimo_contato_assessor)) > 45 THEN 1 ELSE 0 END +
            CASE WHEN (STRFTIME('%m-%d', dc.dt_nascimento)) = STRFTIME('%m-%d', '2026-09-30') OR (STRFTIME('%m-%d', dc.dt_abertura_conta)) = STRFTIME('%m-%d', '2026-09-30') THEN 1 ELSE 0 END +
            CASE WHEN dc.uf_cliente IS NOT NULL AND dac.uf_base IS NOT NULL AND dac.uf_base = dc.uf_cliente THEN 1 ELSE 0 END +
            CASE WHEN COALESCE(c.patrimonio_total, 0) >= 500000 AND COALESCE(dc.termo_cvm179_assinado, 0) = 0 THEN 1 ELSE 0 END
        )
    AS INTEGER) AS score_crm_relacionamento_total

FROM
    Dim_Clientes dc
LEFT JOIN
    Dim_Assessores_Canais dac ON dac.codigo_assessor = dc.codigo_assessor
LEFT JOIN (
    SELECT
        id_cliente,
        SUM(valor_atual_mercado) AS patrimonio_total
    FROM
        Fato_Custodia
    GROUP BY
        id_cliente
) c ON dc.id_cliente = c.id_cliente;