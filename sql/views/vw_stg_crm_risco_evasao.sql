DROP VIEW IF EXISTS vw_stg_crm_risco_evasao;

CREATE VIEW vw_stg_crm_risco_evasao AS
WITH historico_patrimonio_mensal AS (
    -- CTE 1: Captura o patrimônio atual e busca o mês anterior via LAG()
    SELECT
        CAST(id_cliente AS INTEGER) AS id_cliente,
        data_historico,
        CAST(valor_aplicado_inicial_somado AS REAL) AS aplicado_atual,
        CAST(valor_patrimonio_atualizado_somado AS REAL) AS patrimonio_atual,
        CAST(
            LAG(valor_patrimonio_atualizado_somado) OVER (
                PARTITION BY id_cliente
                ORDER BY data_historico ASC
            )
        AS REAL) AS patrimonio_mes_anterior
    FROM vw_patrimonio_consolidado_cliente
),

movimentacao_financeira_nnm AS (
    -- CTE 2: Captura o fluxo líquido de capital (NNM) ajustando a data por SUBSTR
    SELECT
        CAST(pc.id_cliente AS INTEGER) AS id_cliente,
        pc.data_historico,
        CAST(COALESCE(nnm.valor_movimentacao, 0) AS REAL) AS valor_movimentacao
    FROM
        vw_patrimonio_consolidado_cliente pc
    LEFT JOIN
        vw_nnm nnm 
        ON pc.id_cliente = nnm.id_cliente
        AND SUBSTR(pc.data_historico, 1, 7) = nnm.mes_referencia
),
        
perfil_mercado_nps AS ( 
    -- CTE 3: Traz o Share of Wallet, a maior nota NPS e o indicador de Open Finance por cliente
    SELECT
        CAST(dc.id_cliente AS INTEGER) AS id_cliente,
        dc.open_finance_ativo,
        CAST(MAX(npsa.nota_nps) AS INTEGER) AS nota_nps,
        CAST(COALESCE(sow.share_of_wallet_pct, 100.0) AS REAL) AS share_of_wallet_pct
    FROM
        Dim_Clientes dc
    LEFT JOIN vw_share_of_wallet sow ON dc.id_cliente = sow.id_cliente
    LEFT JOIN vw_nps_assessor npsa ON dc.id_cliente = npsa.id_cliente
    GROUP BY dc.id_cliente, dc.open_finance_ativo, sow.share_of_wallet_pct
),

-- CTE 4: Isola apenas a linha da data mais recente (último mês) de cada cliente
ultima_posicao_cliente AS (
    SELECT
        CAST(id_cliente AS INTEGER) AS id_cliente,
        MAX(data_historico) AS ultima_data
    FROM historico_patrimonio_mensal
    GROUP BY id_cliente
)

-- SELECT Principal
SELECT
    hp.id_cliente,
    hp.data_historico,
    CAST(ROUND(hp.patrimonio_atual, 2) AS REAL) AS patrimonio_atual,
    CAST(ROUND(hp.patrimonio_mes_anterior, 2) AS REAL) AS patrimonio_mes_anterior,
    CAST(mf.valor_movimentacao AS REAL) AS valor_movimentacao,
    
    -- Percentual do patrimônio sacado (Força REAL)
    CAST(
        ROUND((COALESCE(mf.valor_movimentacao, 0) / NULLIF(hp.patrimonio_mes_anterior, 0)) * 100, 2)
    AS REAL) AS pct_patrimonio_sacado,
    
    pmn.share_of_wallet_pct,
    pmn.nota_nps,
    pmn.open_finance_ativo,
    
    -- Flags Booleanas Puras (Força INTEGER)
    CAST(
        CASE 
            WHEN ROUND((hp.patrimonio_atual / NULLIF(hp.patrimonio_mes_anterior, 0)) - 1, 4) <= -0.30 THEN 1
            ELSE 0
        END
    AS INTEGER) AS flag_queda_aum_mes_pct,
    
    CAST(
        CASE
            WHEN hp.patrimonio_atual <= 1000 AND COALESCE(hp.patrimonio_mes_anterior, 0) > 5000 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_conta_quase_zerada,
    
    CAST(
        CASE 
            WHEN pmn.nota_nps BETWEEN 0 AND 6 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_nps_detrator,

    CAST(
        CASE 
            WHEN pmn.nota_nps BETWEEN 7 AND 8 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_nps_neutro,
    
    CAST(
        CASE 
            WHEN pmn.nota_nps BETWEEN 9 AND 10 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_nps_promotor,
    
    CAST(
        CASE
            WHEN (COALESCE(mf.valor_movimentacao, 0) / NULLIF(hp.patrimonio_mes_anterior, 0)) <= -0.05 THEN 1 
            ELSE 0
        END
    AS INTEGER) AS flag_saque_expressivo,
    
    CAST(
        CASE 
            WHEN pmn.share_of_wallet_pct < 30.0 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_baixo_share_of_wallet,
    
    CAST(
        CASE 
            WHEN COALESCE(pmn.open_finance_ativo, 0) = 0 THEN 1 
            ELSE 0 
        END
    AS INTEGER) AS flag_sem_open_finance,
    
    -- CONSOLIDADO: Contagem de gatilhos de RISCO ativos (Força INTEGER)
    CAST(
        (
            CASE WHEN ROUND((hp.patrimonio_atual / NULLIF(hp.patrimonio_mes_anterior, 0)) - 1, 4) <= -0.30 THEN 1 ELSE 0 END +
            CASE WHEN hp.patrimonio_atual <= 1000 AND COALESCE(hp.patrimonio_mes_anterior, 0) > 5000 THEN 1 ELSE 0 END +
            CASE WHEN pmn.nota_nps BETWEEN 0 AND 6 THEN 1 ELSE 0 END +
            CASE WHEN pmn.nota_nps BETWEEN 7 AND 8 THEN 1 ELSE 0 END +
            CASE WHEN (COALESCE(mf.valor_movimentacao, 0) / NULLIF(hp.patrimonio_mes_anterior, 0)) <= -0.05 THEN 1 ELSE 0 END +
            CASE WHEN pmn.share_of_wallet_pct < 30.0 THEN 1 ELSE 0 END
        )
    AS INTEGER) AS score_total_crm_evasao

FROM
    historico_patrimonio_mensal hp
INNER JOIN
    ultima_posicao_cliente upc
    ON hp.id_cliente = upc.id_cliente
    AND hp.data_historico = upc.ultima_data
LEFT JOIN
    movimentacao_financeira_nnm mf
    ON hp.id_cliente = mf.id_cliente
    AND hp.data_historico = mf.data_historico
LEFT JOIN
    perfil_mercado_nps pmn 
    ON hp.id_cliente = pmn.id_cliente;