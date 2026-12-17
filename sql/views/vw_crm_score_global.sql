
DROP VIEW IF EXISTS vw_crm_score_global;
CREATE VIEW vw_crm_score_global AS
SELECT
    dc.id_cliente,
    dc.nome_cliente,
    dc.perfil_risco,
    dc.codigo_assessor,
    -- Indicador explícito para segmentação no Power BI
    CAST(COALESCE(cus.flag_conta_sem_custodia, 0) AS INTEGER) AS flag_conta_sem_custodia,
    
    -- =========================================================================
    -- 1. ALERTAS CRÍTICOS (Pisca-Alerta / Textos & Contagem)
    -- =========================================================================
    CAST(
        TRIM(
            COALESCE(CASE WHEN rel.flag_abandono_critico = 1          THEN 'ABANDONO CRÍTICO (>180 dias) | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_nps_detrator = 1              THEN 'NPS DETRATOR | ' END, '') ||
            COALESCE(CASE WHEN com.flag_suitability_vencido = 1     THEN 'SUITABILITY VENCIDO | ' END, '') ||
            COALESCE(CASE WHEN com.flag_desenquadramento_conservador = 1 THEN 'DESENQUADRAMENTO CONSERVADOR | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_estouro_fgc = 1               THEN 'ESTOURO DE FGC (>250k) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_saldo_negativo_critico = 1    THEN 'SALDO NEGATIVO CRÍTICO (< -1k) | ' END, ''),
            '| '
        )
    AS TEXT) AS alertas_criticos,
    
    -- Contagem de Alertas Críticos (0 = Limpo, 1, 2, 3... = Urgência Cumulativa)
    CAST(
        (
            COALESCE(rel.flag_abandono_critico, 0) +
            COALESCE(ris.flag_nps_detrator, 0) +
            COALESCE(com.flag_suitability_vencido, 0) +
            COALESCE(com.flag_desenquadramento_conservador, 0) +
            COALESCE(cus.flag_estouro_fgc, 0) +
            COALESCE(cus.flag_saldo_negativo_critico, 0)
        )
    AS INTEGER) AS qtd_alertas_criticos,
    
    -- =========================================================================
    -- 2. SCORE DE DEFESA & RETENÇÃO (Pesos Ajustados por Controlabilidade)
    -- =========================================================================
    -- A. Soma Pura de Riscos Isolados
    CAST(
        (
            (COALESCE(ris.flag_nps_detrator, 0) * 20) +          -- Insatisfação crítica
            (COALESCE(ris.flag_saque_expressivo, 0) * 20) +       -- Saque em conta (Ação Direta)
            (COALESCE(rel.flag_abandono_medio, 0) * 15) +        -- Gestão de contato do assessor
            (COALESCE(ris.flag_conta_quase_zerada, 0) * 15) +
            (COALESCE(cus.flag_conta_sem_custodia, 0) * 15) +
            (COALESCE(ris.flag_queda_aum_mes_pct, 0) * 10) +      -- Oscilação de mercado
            (COALESCE(com.flag_concentracao, 0) * 10) +
            (COALESCE(ris.flag_nps_neutro, 0) * 5) +
            (COALESCE(rel.flag_abandono_leve, 0) * 5) +
            (COALESCE(ris.flag_baixo_share_of_wallet, 0) * 5) +
            (COALESCE(cus.flag_desagio_mtm, 0) * 5)
        )
    AS INTEGER) AS score_defesa_base,

    -- B. Apenas Bônus de Combos de Gravidade
    CAST(
        (
            (CASE WHEN COALESCE(ris.flag_nps_detrator, 0) = 1 AND COALESCE(ris.flag_saque_expressivo, 0) = 1 THEN 15 ELSE 0 END) +
            (CASE WHEN COALESCE(ris.flag_conta_quase_zerada, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) THEN 20 ELSE 0 END) +
            (CASE WHEN COALESCE(cus.flag_saldo_negativo_critico, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) THEN 25 ELSE 0 END)
        )
    AS INTEGER) AS bonus_combos_defesa,

    -- C. Score Final de Defesa (Base + Bônus)
    CAST(
        (
            (COALESCE(ris.flag_nps_detrator, 0) * 20) +
            (COALESCE(ris.flag_saque_expressivo, 0) * 20) +
            (COALESCE(rel.flag_abandono_medio, 0) * 15) +
            (COALESCE(ris.flag_conta_quase_zerada, 0) * 15) +
            (COALESCE(cus.flag_conta_sem_custodia, 0) * 15) +
            (COALESCE(ris.flag_queda_aum_mes_pct, 0) * 10) +
            (COALESCE(com.flag_concentracao, 0) * 10) +
            (COALESCE(ris.flag_nps_neutro, 0) * 5) +
            (COALESCE(rel.flag_abandono_leve, 0) * 5) +
            (COALESCE(ris.flag_baixo_share_of_wallet, 0) * 5) +
            (COALESCE(cus.flag_desagio_mtm, 0) * 5) +
            (CASE WHEN COALESCE(ris.flag_nps_detrator, 0) = 1 AND COALESCE(ris.flag_saque_expressivo, 0) = 1 THEN 15 ELSE 0 END) +
            (CASE WHEN COALESCE(ris.flag_conta_quase_zerada, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) THEN 20 ELSE 0 END) +
            (CASE WHEN COALESCE(cus.flag_saldo_negativo_critico, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) THEN 25 ELSE 0 END)
        )
    AS INTEGER) AS score_defesa_total,
    
    -- Pauta de Abordagem Descritiva de Defesa para o Assessor
    CAST(
        TRIM(
            COALESCE(CASE WHEN ris.flag_nps_detrator = 1          THEN 'NPS Detrator (Insatisfação) | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_saque_expressivo = 1      THEN 'Saque Expressivo (>5%) | ' END, '') ||
            COALESCE(CASE WHEN rel.flag_abandono_medio = 1       THEN 'Sem contato 121-180 dias | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_conta_quase_zerada = 1    THEN 'Conta Quase Zerada | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_conta_sem_custodia = 1 THEN 'Conta sem custódia (risco de inatividade) | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_queda_aum_mes_pct = 1     THEN 'Queda AUM >30% | ' END, '') ||
            COALESCE(CASE WHEN com.flag_concentracao = 1        THEN 'Concentração >70% | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_nps_neutro = 1            THEN 'NPS Neutro | ' END, '') ||
            COALESCE(CASE WHEN rel.flag_abandono_leve = 1        THEN 'Sem contato 61-120 dias | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_baixo_share_of_wallet = 1 THEN 'Baixo Share of Wallet (<30%) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_desagio_mtm = 1           THEN 'Deságio MTM (Carrego) | ' END, '') ||
            COALESCE(
                CASE 
                    WHEN COALESCE(ris.flag_nps_detrator, 0) = 1 AND COALESCE(ris.flag_saque_expressivo, 0) = 1 
                    THEN 'BÔNUS: Combo Insatisfeito Sacando (+15) | ' 
                END, ''
            ) ||
            COALESCE(
                CASE 
                    WHEN COALESCE(ris.flag_conta_quase_zerada, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) 
                    THEN 'BÔNUS: Combo Esvaziamento & Abandono (+20) | ' 
                END, ''
            ) ||
            COALESCE(
                CASE 
                    WHEN COALESCE(cus.flag_saldo_negativo_critico, 0) = 1 AND (COALESCE(rel.flag_abandono_medio, 0) = 1 OR COALESCE(rel.flag_abandono_critico, 0) = 1) 
                    THEN 'BÔNUS: Combo Conta Devedora + Abandono (+25) | ' 
                END, ''
            ),
            '| '
        )
    AS TEXT) AS motivos_defesa,

    -- =========================================================================
    -- 3. SCORE DE ATAQUE & PROPENSÃO (Pesos Ajustados por Controlabilidade)
    -- =========================================================================
    -- A. Soma Pura de Oportunidades Isoladas
    CAST(
        (
            (COALESCE(cus.flag_liquidez_ociosa, 0) * 20) +        -- Dinheiro em conta (Ação imediata)
            (COALESCE(cus.flag_vencimento_proximo, 0) * 15) +     -- Giro obrigatório em 60 dias
            (COALESCE(cus.flag_pos_liquido_relevante, 0) * 15) +  -- Selic/CDI disponível
            (COALESCE(rel.flag_termo_cvm, 0) * 10) +             -- Negociação CVM 179 / Fee-Based
            (COALESCE(com.flag_subalocacao_arrojado, 0) * 10) +
            (COALESCE(res.flag_desvio_conservador, 0) * 5) +
            (COALESCE(ris.flag_sem_open_finance, 0) * 5) +
            (COALESCE(ris.flag_nps_promotor, 0) * 5) +
            (COALESCE(rel.flag_aniversarios, 0) * 5) +
            (COALESCE(cus.flag_saldo_negativo_leve, 0) * 5) +
            (COALESCE(cus.flag_ganho_mtm, 0) * 3) +
            (COALESCE(cus.flag_ir_minimo_15, 0) * 2) +
            (COALESCE(res.flag_desvio_moderado_arrojado, 0) * 3) +
            (COALESCE(rel.flag_geolocalizacao, 0) * 2)
        )
    AS INTEGER) AS score_ataque_base,

    -- B. Apenas Bônus de Combos de Propensão Comercial
    CAST(
        (
            (CASE WHEN COALESCE(ris.flag_nps_promotor, 0) = 1 AND (COALESCE(ris.flag_sem_open_finance, 0) = 1 OR COALESCE(ris.flag_baixo_share_of_wallet, 0) = 1) THEN 20 ELSE 0 END) +
            (CASE WHEN COALESCE(com.flag_subalocacao_arrojado, 0) = 1 AND COALESCE(cus.flag_liquidez_ociosa, 0) = 1 THEN 15 ELSE 0 END)
        )
    AS INTEGER) AS bonus_combos_ataque,

    -- C. Score Final de Ataque (Base + Bônus)
    CAST(
        (
            (COALESCE(cus.flag_liquidez_ociosa, 0) * 20) +
            (COALESCE(cus.flag_vencimento_proximo, 0) * 15) +
            (COALESCE(cus.flag_pos_liquido_relevante, 0) * 15) +
            (COALESCE(rel.flag_termo_cvm, 0) * 10) +
            (COALESCE(com.flag_subalocacao_arrojado, 0) * 10) +
            (COALESCE(res.flag_desvio_conservador, 0) * 5) +
            (COALESCE(ris.flag_sem_open_finance, 0) * 5) +
            (COALESCE(ris.flag_nps_promotor, 0) * 5) +
            (COALESCE(rel.flag_aniversarios, 0) * 5) +
            (COALESCE(cus.flag_saldo_negativo_leve, 0) * 5) +
            (COALESCE(cus.flag_ganho_mtm, 0) * 3) +
            (COALESCE(cus.flag_ir_minimo_15, 0) * 2) +
            (COALESCE(res.flag_desvio_moderado_arrojado, 0) * 3) +
            (COALESCE(rel.flag_geolocalizacao, 0) * 2) +
            (CASE WHEN COALESCE(ris.flag_nps_promotor, 0) = 1 AND (COALESCE(ris.flag_sem_open_finance, 0) = 1 OR COALESCE(ris.flag_baixo_share_of_wallet, 0) = 1) THEN 20 ELSE 0 END) +
            (CASE WHEN COALESCE(com.flag_subalocacao_arrojado, 0) = 1 AND COALESCE(cus.flag_liquidez_ociosa, 0) = 1 THEN 15 ELSE 0 END)
        )
    AS INTEGER) AS score_ataque_total,

    -- Pauta de Abordagem Descritiva de Ataque para o Assessor
    CAST(
        TRIM(
            COALESCE(CASE WHEN cus.flag_liquidez_ociosa = 1           THEN 'Liquidez Ociosa em Conta | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_vencimento_proximo = 1        THEN 'Vencimento Próximo (60d) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_pos_liquido_relevante = 1     THEN 'Pós-Fixado Relevante (CDI/Selic) | ' END, '') ||
            COALESCE(CASE WHEN rel.flag_termo_cvm = 1                THEN 'Oportunidade Termo CVM 179 | ' END, '') ||
            COALESCE(CASE WHEN com.flag_subalocacao_arrojado = 1    THEN 'Arrojado Subalocado (>70% RF) | ' END, '') ||
            COALESCE(CASE WHEN res.flag_desvio_conservador = 1       THEN 'Rebalanceamento Conservador | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_sem_open_finance = 1          THEN 'Sem Open Finance (Mapear Custódia) | ' END, '') ||
            COALESCE(CASE WHEN ris.flag_nps_promotor = 1              THEN 'NPS Promotor (MGM/Indicação) | ' END, '') ||
            COALESCE(CASE WHEN rel.flag_aniversarios = 1             THEN 'Gatilho Festivo (Aniversário) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_saldo_negativo_leve = 1       THEN 'Saldo Negativo Leve (Cobertura) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_ganho_mtm = 1                 THEN 'Ágio MTM (Giro/Realização) | ' END, '') ||
            COALESCE(CASE WHEN cus.flag_ir_minimo_15 = 1              THEN 'Eficiência Fiscal (IR 15%) | ' END, '') ||
            COALESCE(CASE WHEN res.flag_desvio_moderado_arrojado = 1 THEN 'Rebalanceamento Moderado/Arrojado | ' END, '') ||
            COALESCE(CASE WHEN rel.flag_geolocalizacao = 1           THEN 'Mesmo Estado (Reunião Presencial) | ' END, '') ||
            COALESCE(
                CASE 
                    WHEN COALESCE(ris.flag_nps_promotor, 0) = 1 AND (COALESCE(ris.flag_sem_open_finance, 0) = 1 OR COALESCE(ris.flag_baixo_share_of_wallet, 0) = 1) 
                    THEN 'BÔNUS: Combo Promotor com Potencial de Captura (+20) | ' 
                END, ''
            ) ||
            COALESCE(
                CASE 
                    WHEN COALESCE(com.flag_subalocacao_arrojado, 0) = 1 AND COALESCE(cus.flag_liquidez_ociosa, 0) = 1 
                    THEN 'BÔNUS: Combo Arrojado Subalocado com Dinheiro Parado (+15) | ' 
                END, ''
            ),
            '| '
        )
    AS TEXT) AS motivos_ataque

FROM Dim_Clientes dc
LEFT JOIN vw_stg_crm_relacionamento rel         ON dc.id_cliente = rel.id_cliente
LEFT JOIN vw_stg_crm_compliance com            ON dc.id_cliente = com.id_cliente
LEFT JOIN vw_stg_crm_research_rebalanceamento res ON dc.id_cliente = res.id_cliente
LEFT JOIN vw_stg_crm_oportunidades_custodia cus  ON dc.id_cliente = cus.id_cliente
LEFT JOIN vw_stg_crm_risco_evasao ris            ON dc.id_cliente = ris.id_cliente;