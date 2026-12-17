
DROP VIEW IF EXISTS vw_share_of_wallet;

CREATE VIEW vw_share_of_wallet AS

SELECT
    dc.id_cliente,
    dc.nome_cliente,
    dc.codigo_assessor,
    dc.segmento_cliente,
    dc.conta_zerada,

    -- ALTERADO 1: Patrimônio consolidado em 30/09/2026
    MAX(pc.valor_patrimonio_atualizado_somado) AS aum_interno,

    -- Status do Open Finance
    dc.open_finance_ativo AS status_compartilhamento_open_finance,

    -- AUM Externo (Trata NULL com COALESCE e fixa REAL)
    CAST(COALESCE(SUM(fof.valor_declarado), 0) AS REAL) AS aum_externo,

    -- AUM Total Estimado (Interno + Externo)
    -- ALTERADO 2: Usa patrimônio consolidado
    CAST(
        COALESCE(MAX(pc.valor_patrimonio_atualizado_somado), 0)
        + COALESCE(SUM(fof.valor_declarado), 0)
    AS REAL) AS aum_total_estimado,

    -- Share of Wallet %
    -- ALTERADO 2: Usa patrimônio consolidado
    CAST(
        ROUND(
            (COALESCE(MAX(pc.valor_patrimonio_atualizado_somado), 0) * 100.0) /
            NULLIF(
                COALESCE(MAX(pc.valor_patrimonio_atualizado_somado), 0)
                + COALESCE(SUM(fof.valor_declarado), 0),
                0
            ),
            2
        )
    AS REAL) AS share_of_wallet_pct

FROM
    Dim_Clientes dc

LEFT JOIN
    Fato_Open_Finance fof ON dc.id_cliente = fof.id_cliente

-- ALTERADO 3: Adicionada a view de patrimônio consolidado
LEFT JOIN
    vw_patrimonio_consolidado_cliente pc
    ON dc.id_cliente = pc.id_cliente
    AND pc.data_historico = '2026-09-30'

WHERE
    dc.open_finance_ativo = 1 -- Filtra apenas clientes com Open Finance ativo

GROUP BY
    dc.id_cliente,
    dc.nome_cliente,
    dc.codigo_assessor,
    dc.segmento_cliente,
    dc.conta_zerada,
    dc.open_finance_ativo;
