DROP VIEW IF EXISTS vw_dre_gerencial_mensal;

CREATE VIEW vw_dre_gerencial_mensal AS
SELECT
    mes_referencia,
    
    -- 0. Indicador de Escala (AUM Total sob Gestão)
    CAST(SUM(CASE WHEN rubrica_dre = 'AUM Total Custódia' THEN valor ELSE 0 END) AS REAL) AS aum_total_custodia,
    
    -- 1. Faturamento e Deduções
    CAST(SUM(CASE WHEN rubrica_dre IN ('Receita de Rebate', 'Receita Fee-Based', 'Receita Corretagem e Campanha') THEN valor ELSE 0 END) AS REAL) AS receita_bruta_total,
    CAST(SUM(CASE WHEN rubrica_dre = 'Impostos Diretos (PIS/COFINS/ISS)' THEN valor ELSE 0 END) AS REAL) AS deducoes_impostos,
    
    -- 2. Receita Líquida (Bruta - Impostos)
    CAST(
        SUM(CASE WHEN rubrica_dre IN ('Receita de Rebate', 'Receita Fee-Based', 'Receita Corretagem e Campanha') THEN valor ELSE 0 END)
        + SUM(CASE WHEN rubrica_dre = 'Impostos Diretos (PIS/COFINS/ISS)' THEN valor ELSE 0 END)
    AS REAL) AS receita_liquida,
    
    -- 3. Custos Variáveis (Repasse)
    CAST(SUM(CASE WHEN rubrica_dre = 'Repasse Assessores / B2B' THEN valor ELSE 0 END) AS REAL) AS repasse_comercial,
    
    -- 4. Receita Líquida Retida / Net Revenue
    CAST(SUM(CASE WHEN rubrica_dre = '(=) Receita Líquida Retida (Net Revenue)' THEN valor ELSE 0 END) AS REAL) AS receita_liquida_retida,
    
    -- 5. Custos Operacionais Fixos (OPEX)
    CAST(SUM(CASE WHEN rubrica_dre IN ('Tecnologia e Plataforma', 'Estrutura Administrativa', 'Marketing e Eventos') THEN valor ELSE 0 END) AS REAL) AS despesas_operacionais,
    
    -- 6. Resultado Operacional (EBITDA)
    CAST(SUM(CASE WHEN rubrica_dre = '(=) EBITDA / Resultado Operacional' THEN valor ELSE 0 END) AS REAL) AS ebitda,
    
    -- 7. Depreciação, EBIT, Resultado Financeiro e LAIR (Lucro Antes do IR)
    CAST(SUM(CASE WHEN rubrica_dre = 'Depreciação e Amortização' THEN valor ELSE 0 END) AS REAL) AS depreciacao_amortizacao,
    CAST(SUM(CASE WHEN rubrica_dre = '(=) EBIT / Resultado Operacional com D&A' THEN valor ELSE 0 END) AS REAL) AS ebit,
    CAST(SUM(CASE WHEN rubrica_dre = 'Resultado Financeiro Líquido' THEN valor ELSE 0 END) AS REAL) AS resultado_financeiro,
    CAST(SUM(CASE WHEN rubrica_dre = '(=) Lucro Antes do IR e CSLL (LAIR)' THEN valor ELSE 0 END) AS REAL) AS lair,
    
    -- 8. Impostos sobre o Lucro e Linha Final (Lucro Líquido)
    CAST(SUM(CASE WHEN rubrica_dre = 'IRPJ e CSLL Estimados' THEN valor ELSE 0 END) AS REAL) AS imposto_sobre_lucro,
    CAST(SUM(CASE WHEN rubrica_dre = '(=) Lucro Líquido do Exercício' THEN valor ELSE 0 END) AS REAL) AS lucro_liquido,
    
    -- 9. Indicador de Eficiência (Margem EBITDA %)
    CAST(
        ROUND(
            (SUM(CASE WHEN rubrica_dre = '(=) EBITDA / Resultado Operacional' THEN valor ELSE 0 END) * 100.0) /
            NULLIF(
                SUM(CASE WHEN rubrica_dre IN ('Receita de Rebate', 'Receita Fee-Based', 'Receita Corretagem e Campanha') THEN valor ELSE 0 END)
                + SUM(CASE WHEN rubrica_dre = 'Impostos Diretos (PIS/COFINS/ISS)' THEN valor ELSE 0 END), 
                0
            ), 
            2
        )
    AS REAL) AS margem_ebitda_pct
FROM
    Fato_DRE fd
GROUP BY
    mes_referencia;