CREATE VIEW vw_nps_assessor AS
SELECT
	fn.id_avaliacao,
	dc.id_cliente,
	dc.nome_cliente,
	fn.data_pesquisa,
	dc.codigo_assessor,
	dac.nome AS nome_assessor,
	dac.segmento_mesa,
	dac.tipo_canal,
	dac.uf_base,
	dc.uf_cliente,
	fn.nota_nps,
	fn.classificacao,
	fn.comentario_cliente
FROM
	Fato_NPS fn
LEFT JOIN
	Dim_Clientes dc ON dc.id_cliente = fn.id_cliente
LEFT JOIN
	Dim_Assessores_Canais dac ON dac.codigo_assessor = dc.codigo_assessor;