DROP VIEW IF EXISTS vw_receitas_fee_base;

CREATE VIEW vw_receitas_fee_base AS
SELECT
    dc.id_cliente,
    dc.codigo_assessor, 
    fc.id_custodia,
    dp.id_produto,
    dp.classe_ativo,
    fc.valor_atual_mercado AS patrimonio_alocado,
    dp.fee_rebate_anual,
    dc.termo_cvm179_assinado,
    CASE
    	WHEN dc.termo_cvm179_assinado = 1
    	THEN 'Fee-Based'
    	ELSE 'Rebate'
    END AS modalidade_receita,
    
    CASE
    	WHEN dc.termo_cvm179_assinado = 1
    	THEN 0.0065
    	ELSE dp.fee_rebate_anual
    END AS taxa_remuneracao_aplicada,
    
    
    -- Receita Anual Estimada (Multiplicação * corrigida e envolvida em CAST AS REAL)
    CAST(
        ROUND(fc.valor_atual_mercado * 
        CASE
        	WHEN dc.termo_cvm179_assinado = 1
        	THEN 0.0065
        	ELSE dp.fee_rebate_anual
        END,
        2
     )
    AS REAL) AS receita_anual_estimada

FROM
    Fato_Custodia fc 
    LEFT JOIN Dim_Clientes dc ON dc.id_cliente = fc.id_cliente
    LEFT JOIN Dim_Produtos dp ON dp.id_produto = fc.id_produto