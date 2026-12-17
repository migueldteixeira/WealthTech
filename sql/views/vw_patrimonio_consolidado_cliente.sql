DROP VIEW IF EXISTS vw_patrimonio_consolidado_cliente;

CREATE VIEW vw_patrimonio_consolidado_cliente AS
SELECT
    id_cliente,
    data_historico,
    CAST(SUM(valor_aplicado_inicial) AS REAL)                                 AS valor_aplicado_inicial_somado,
    CAST(SUM(valor_patrimonio_atualizado) AS REAL)                            AS valor_patrimonio_atualizado_somado,
    
    -- Rentabilidade Global % (Envelopada com CAST para eliminar 'ANY')
    CAST(
        ROUND(((SUM(vph.valor_patrimonio_atualizado) / SUM(vph.valor_aplicado_inicial)) - 1) * 100, 2)
    AS REAL)                                                                  AS rentabiliade_global_pct

FROM
    vw_patrimonio_historico vph 
GROUP BY
    id_cliente,
    data_historico;