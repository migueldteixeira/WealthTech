-- CRM: gatilhos ativos por cliente e categoria (Crítico / Defesa / Ataque).
-- Usa as flags das 5 views stg, sem recalcular scores nem armazenar AUM.
-- O dicionario define METADADOS (rótulo / pontos exibidos), NÃO é a origem
-- dos pesos. Se pesos mudarem em vw_crm_score_global, atualizar aqui também.
-- Granularidade: 1 linha por cliente + categoria_score + codigo_gatilho.
-- AUM por gatilho: medida de clientes distintos via Dim_Clientes/Fato_Custodia.
-- Não somar AUM de gatilhos: o mesmo cliente pode ter vários alertas.
-- As regras de Crítico usam contagem, portanto pontos NULL.

DROP VIEW IF EXISTS vw_crm_detalhamento_gatilhos;

CREATE VIEW vw_crm_detalhamento_gatilhos AS

WITH base AS MATERIALIZED (

    -- Busca todos os clientes e as 30+ flags de uma vez

    SELECT
        dc.id_cliente,
        dc.codigo_assessor,
        COALESCE(com.flag_concentracao, 0) AS f_concentracao,
        COALESCE(com.flag_desenquadramento_conservador, 0) AS f_desenquad_conservador,
        COALESCE(com.flag_subalocacao_arrojado, 0) AS f_subalocacao_arrojado,
        COALESCE(com.flag_suitability_vencido, 0) AS f_suitability_vencido,
        COALESCE(cus.flag_desagio_mtm, 0) AS f_desagio_mtm,
        COALESCE(cus.flag_conta_sem_custodia, 0) AS f_conta_sem_custodia,
        COALESCE(cus.flag_estouro_fgc, 0) AS f_estouro_fgc,
        COALESCE(cus.flag_ganho_mtm, 0) AS f_ganho_mtm,
        COALESCE(cus.flag_ir_minimo_15, 0) AS f_ir_minimo_15,
        COALESCE(cus.flag_liquidez_ociosa, 0) AS f_liquidez_ociosa,
        COALESCE(cus.flag_pos_liquido_relevante, 0) AS f_pos_liquido_relevante,
        COALESCE(cus.flag_saldo_negativo_critico, 0) AS f_saldo_neg_critico,
        COALESCE(cus.flag_saldo_negativo_leve, 0) AS f_saldo_neg_leve,
        COALESCE(cus.flag_vencimento_proximo, 0) AS f_vencimento_proximo,
        COALESCE(rel.flag_abandono_critico, 0) AS f_abandono_critico,
        COALESCE(rel.flag_abandono_leve, 0) AS f_abandono_leve,
        COALESCE(rel.flag_abandono_medio, 0) AS f_abandono_medio,
        COALESCE(rel.flag_aniversarios, 0) AS f_aniversarios,
        COALESCE(rel.flag_geolocalizacao, 0) AS f_geolocalizacao,
        COALESCE(rel.flag_termo_cvm, 0) AS f_termo_cvm,
        COALESCE(res.flag_desvio_conservador, 0) AS f_desvio_conservador,
        COALESCE(res.flag_desvio_moderado_arrojado, 0) AS f_desvio_moder_arrojado,
        COALESCE(ris.flag_baixo_share_of_wallet, 0) AS f_baixo_share,
        COALESCE(ris.flag_conta_quase_zerada, 0) AS f_conta_quase_zerada,
        COALESCE(ris.flag_nps_detrator, 0) AS f_nps_detrator,
        COALESCE(ris.flag_nps_neutro, 0) AS f_nps_neutro,
        COALESCE(ris.flag_nps_promotor, 0) AS f_nps_promotor,
        COALESCE(ris.flag_queda_aum_mes_pct, 0) AS f_queda_aum,
        COALESCE(ris.flag_saque_expressivo, 0) AS f_saque_expressivo,
        COALESCE(ris.flag_sem_open_finance, 0) AS f_sem_open_finance

    FROM Dim_Clientes dc

    LEFT JOIN vw_stg_crm_relacionamento rel ON rel.id_cliente = dc.id_cliente
    LEFT JOIN vw_stg_crm_compliance com ON com.id_cliente = dc.id_cliente
    LEFT JOIN vw_stg_crm_research_rebalanceamento res ON res.id_cliente = dc.id_cliente
    LEFT JOIN vw_stg_crm_oportunidades_custodia cus ON cus.id_cliente = dc.id_cliente
    LEFT JOIN vw_stg_crm_risco_evasao ris ON ris.id_cliente = dc.id_cliente
),

dicionario AS (

    -- Dicionário Mestre de Gatilhos: Categoria | Código | Nome | Tipo | Pontos

    SELECT 'Crítico' as cat, 'abandono_critico' as cod, 'Abandono crítico (>180 dias)' as nome, 'Alerta' as tipo, NULL as pts UNION ALL
    SELECT 'Crítico', 'nps_detrator', 'NPS detrator', 'Alerta', NULL UNION ALL
    SELECT 'Crítico', 'suitability_vencido', 'Suitability vencido', 'Alerta', NULL UNION ALL
    SELECT 'Crítico', 'desenquadramento_conservador', 'Desenquadramento conservador', 'Alerta', NULL UNION ALL
    SELECT 'Crítico', 'estouro_fgc', 'Exposição FGC (>250k)', 'Alerta', NULL UNION ALL
    SELECT 'Crítico', 'saldo_negativo_critico', 'Saldo negativo crítico', 'Alerta', NULL UNION ALL

    SELECT 'Defesa', 'nps_detrator', 'NPS detrator', 'Fator', 20 UNION ALL
    SELECT 'Defesa', 'saque_expressivo', 'Saque expressivo (>5%)', 'Fator', 20 UNION ALL
    SELECT 'Defesa', 'abandono_medio', 'Sem contato de 121 a 180 dias', 'Fator', 15 UNION ALL
    SELECT 'Defesa', 'conta_quase_zerada', 'Conta quase zerada', 'Fator', 15 UNION ALL
    SELECT 'Defesa', 'conta_sem_custodia', 'Conta sem custódia (risco de inatividade)', 'Fator', 15 UNION ALL
    SELECT 'Defesa', 'queda_aum_mes', 'Queda mensal de AUM >30%', 'Fator', 10 UNION ALL
    SELECT 'Defesa', 'concentracao', 'Concentração por classe >70%', 'Fator', 10 UNION ALL
    SELECT 'Defesa', 'nps_neutro', 'NPS neutro', 'Fator', 5 UNION ALL
    SELECT 'Defesa', 'abandono_leve', 'Sem contato de 61 a 120 dias', 'Fator', 5 UNION ALL
    SELECT 'Defesa', 'baixo_share_of_wallet', 'Baixo Share of Wallet (<30%)', 'Fator', 5 UNION ALL
    SELECT 'Defesa', 'desagio_mtm', 'Deságio MTM', 'Fator', 5 UNION ALL

    SELECT 'Ataque', 'liquidez_ociosa', 'Liquidez ociosa em conta', 'Fator', 20 UNION ALL
    SELECT 'Ataque', 'vencimento_proximo', 'Vencimento próximo (60 dias)', 'Fator', 15 UNION ALL
    SELECT 'Ataque', 'pos_liquido_relevante', 'Pós-fixado relevante (CDI/Selic)', 'Fator', 15 UNION ALL
    SELECT 'Ataque', 'termo_cvm', 'Oportunidade CVM 179', 'Fator', 10 UNION ALL
    SELECT 'Ataque', 'subalocacao_arrojado', 'Arrojado subalocado (>70% RF)', 'Fator', 10 UNION ALL
    SELECT 'Ataque', 'desvio_conservador', 'Rebalanceamento conservador', 'Fator', 5 UNION ALL
    SELECT 'Ataque', 'sem_open_finance', 'Sem Open Finance', 'Fator', 5 UNION ALL
    SELECT 'Ataque', 'nps_promotor', 'NPS promotor', 'Fator', 5 UNION ALL
    SELECT 'Ataque', 'aniversarios', 'Gatilho festivo (aniversário)', 'Fator', 5 UNION ALL
    SELECT 'Ataque', 'saldo_negativo_leve', 'Saldo negativo leve', 'Fator', 5 UNION ALL
    SELECT 'Ataque', 'ganho_mtm', 'Ágio MTM', 'Fator', 3 UNION ALL
    SELECT 'Ataque', 'ir_minimo_15', 'Eficiência fiscal (IR 15%)', 'Fator', 2 UNION ALL
    SELECT 'Ataque', 'desvio_moderado_arrojado', 'Rebalanceamento moderado/arrojado', 'Fator', 3 UNION ALL
    SELECT 'Ataque', 'geolocalizacao', 'Mesmo estado (reunião presencial)', 'Fator', 2 UNION ALL
    
    SELECT 'Defesa', 'combo_insatisfeito_sacando', 'Combo: NPS detrator + saque', 'Bônus', 15 UNION ALL
    SELECT 'Defesa', 'combo_esvaziamento_abandono', 'Combo: conta quase zerada + abandono', 'Bônus', 20 UNION ALL
    SELECT 'Defesa', 'combo_devedor_abandono', 'Combo: saldo negativo + abandono', 'Bônus', 25 UNION ALL
    SELECT 'Ataque', 'combo_promotor_captura', 'Combo: promotor + captura', 'Bônus', 20 UNION ALL
    SELECT 'Ataque', 'combo_arrojado_liquidez', 'Combo: arrojado subalocado + liquidez', 'Bônus', 15
)

SELECT 

    b.id_cliente,
    b.codigo_assessor,
    d.cat AS categoria_score,
    d.cod AS codigo_gatilho,
    d.nome AS gatilho,
    d.tipo AS tipo_gatilho,
    d.pts AS pontos
FROM base b
CROSS JOIN dicionario d
WHERE 

    -- Regras de filtro condicional para cada linha gerada
    (d.cod = 'abandono_critico' AND b.f_abandono_critico = 1) OR
    (d.cod = 'nps_detrator' AND b.f_nps_detrator = 1) OR
    (d.cod = 'suitability_vencido' AND b.f_suitability_vencido = 1) OR
    (d.cod = 'desenquadramento_conservador' AND b.f_desenquad_conservador = 1) OR
    (d.cod = 'estouro_fgc' AND b.f_estouro_fgc = 1) OR
    (d.cod = 'saldo_negativo_critico' AND b.f_saldo_neg_critico = 1) OR
    (d.cod = 'saque_expressivo' AND b.f_saque_expressivo = 1) OR
    (d.cod = 'abandono_medio' AND b.f_abandono_medio = 1) OR
    (d.cod = 'conta_quase_zerada' AND b.f_conta_quase_zerada = 1) OR
    (d.cod = 'queda_aum_mes' AND b.f_queda_aum = 1) OR
    (d.cod = 'concentracao' AND b.f_concentracao = 1) OR
    (d.cod = 'nps_neutro' AND b.f_nps_neutro = 1) OR
    (d.cod = 'abandono_leve' AND b.f_abandono_leve = 1) OR
    (d.cod = 'baixo_share_of_wallet' AND b.f_baixo_share = 1) OR
    (d.cod = 'desagio_mtm' AND b.f_desagio_mtm = 1) OR
    (d.cod = 'conta_sem_custodia' AND b.f_conta_sem_custodia = 1) OR
    (d.cod = 'liquidez_ociosa' AND b.f_liquidez_ociosa = 1) OR
    (d.cod = 'vencimento_proximo' AND b.f_vencimento_proximo = 1) OR
    (d.cod = 'pos_liquido_relevante' AND b.f_pos_liquido_relevante = 1) OR
    (d.cod = 'termo_cvm' AND b.f_termo_cvm = 1) OR
    (d.cod = 'subalocacao_arrojado' AND b.f_subalocacao_arrojado = 1) OR
    (d.cod = 'desvio_conservador' AND b.f_desvio_conservador = 1) OR
    (d.cod = 'sem_open_finance' AND b.f_sem_open_finance = 1) OR
    (d.cod = 'nps_promotor' AND b.f_nps_promotor = 1) OR
    (d.cod = 'aniversarios' AND b.f_aniversarios = 1) OR
    (d.cod = 'saldo_negativo_leve' AND b.f_saldo_neg_leve = 1) OR
    (d.cod = 'ganho_mtm' AND b.f_ganho_mtm = 1) OR
    (d.cod = 'ir_minimo_15' AND b.f_ir_minimo_15 = 1) OR
    (d.cod = 'desvio_moderado_arrojado' AND b.f_desvio_moder_arrojado = 1) OR
    (d.cod = 'geolocalizacao' AND b.f_geolocalizacao = 1) OR

    -- Combos Bônus

    (d.cod = 'combo_insatisfeito_sacando' AND b.f_nps_detrator = 1 AND b.f_saque_expressivo = 1) OR
    (d.cod = 'combo_esvaziamento_abandono' AND b.f_conta_quase_zerada = 1 AND (b.f_abandono_medio = 1 OR b.f_abandono_critico = 1)) OR
    (d.cod = 'combo_devedor_abandono' AND b.f_saldo_neg_critico = 1 AND (b.f_abandono_medio = 1 OR b.f_abandono_critico = 1)) OR
    (d.cod = 'combo_promotor_captura' AND b.f_nps_promotor = 1 AND (b.f_sem_open_finance = 1 OR b.f_baixo_share = 1)) OR
    (d.cod = 'combo_arrojado_liquidez' AND b.f_subalocacao_arrojado = 1 AND b.f_liquidez_ociosa = 1);