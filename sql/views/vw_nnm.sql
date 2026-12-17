CREATE VIEW vw_nnm AS
SELECT
	fpc.id_performance,
	dc.id_cliente,
	dc.nome_cliente,
	dc.uf_cliente,
	fpc.mes_referencia,
	dac.codigo_assessor,
	dac.nome AS nome_assessor,
	dac.uf_base AS uf_assessor,
	dac.tipo_canal,
	dac.segmento_mesa,
	fpc.net_new_money AS valor_movimentacao
FROM
	Fato_Performance_Comercial fpc
LEFT JOIN
	Dim_Clientes dc ON dc.id_cliente = fpc.id_cliente
LEFT JOIN
	Dim_Assessores_Canais dac ON dac.codigo_assessor = fpc.codigo_assessor;
