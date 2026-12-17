DROP VIEW IF EXISTS vw_performance_comercial;
CREATE VIEW vw_performance_comercial AS
SELECT 
    fcm.id_performance_receita,
    fcm.mes_referencia,
    fcm.codigo_assessor,
    da.nome AS nome_assessor,
    da.segmento_mesa,
    fcm.aum_mensal,
    fcm.receita_bruta_gerada,
    fcm.receita_feebased,
    fcm.receita_rebate,
    fcm.receita_campanha,
    fcm.meta_receita_mensal,
    -- Uma coluna já calculando o excedente/déficit nominal ajuda muito no BI
    (fcm.receita_campanha - fcm.meta_receita_mensal) AS diferenca_para_meta
FROM Fato_Comercial_Mensal fcm
JOIN Dim_Assessores_Canais da ON fcm.codigo_assessor = da.codigo_assessor;