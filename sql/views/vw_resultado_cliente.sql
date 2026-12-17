CREATE VIEW vw_resultado_cliente AS
SELECT
    dc.id_cliente,
    dp.classe_ativo,
    
    -- Total Aplicado (Força REAL)
    CAST(SUM(fc.valor_aplicado_inicial) AS REAL)                                AS total_aplicado,
    
    -- Total Atual de Mercado (Força REAL)
    CAST(SUM(fc.valor_atual_mercado) AS REAL)                                   AS total_atual_mercado,
    
    -- Resultado Financeiro em R$ (Força REAL)
    CAST(SUM(fc.valor_atual_mercado) - SUM(fc.valor_aplicado_inicial) AS REAL)   AS resultado_financeiro,
    
    -- Rentabilidade % (Envelopado em CAST e protegido contra divisão por zero)
    CAST(
        ROUND(
            ((SUM(fc.valor_atual_mercado) / NULLIF(SUM(fc.valor_aplicado_inicial), 0)) - 1) * 100, 
            2
        )
    AS REAL)                                                                    AS rentabilidade_pct

FROM
    Fato_Custodia fc 
LEFT JOIN
    Dim_Produtos dp ON dp.id_produto = fc.id_produto 
LEFT JOIN
    Dim_Clientes dc ON dc.id_cliente = fc.id_cliente
GROUP BY
    dc.id_cliente,
    dp.classe_ativo;