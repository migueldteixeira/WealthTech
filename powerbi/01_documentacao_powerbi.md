# WealthTech | Power BI

## 1. Visão geral

O WealthTech é um projeto independente de análise de dados voltado à gestão da área de distribuição de uma corretora de investimentos fictícia. O objetivo é acompanhar o desempenho financeiro e comercial, identificar oportunidades de expansão da carteira e desenvolver um modelo de priorização do atendimento aos clientes.

A base reúne 5.000 clientes e 21 assessores e mesas de atendimento (Private, Alta Renda, Digital e B2B). Os dados foram gerados em Python, organizados em SQLite e analisados no Power BI. Parte da precificação histórica utiliza referências de mercado obtidas por API; os clientes, posições, movimentações, receitas e relacionamentos são simulados. Os resultados servem para demonstrar processos de análise, construção de indicadores e tomada de decisão, não para representar o desempenho de uma instituição real.

### Data de referência e escopo

A data-base patrimonial é **30/09/2026**. Para permitir comparações anuais completas, a DRE e a performance comercial foram simuladas até dezembro de 2026.

| Base | Período de análise |
| --- | --- |
| DRE e performance comercial | Jan/2025 a dez/2026 (12 competências por ano) |
| NNM comercial e pesquisas NPS | Jan/2025 a dez/2026 |
| Custódia, cadastro, Research e Open Finance | Posição de 30/09/2026 |
| CRM | Posição patrimonial e cadastral de 30/09/2026, com sinais de NPS da série simulada |
| Abertura de contas no Comercial | Jan/2025 a set/2026 |
| Cliente 360º | Posição de set/2026; NNM histórico desde jan/2025 e últimos 12 meses até set/2026 |
| Fee-Based | Projeção anual sobre a custódia de set/2026 |

O histórico comercial de AUM foi gerado a partir de premissas de crescimento patrimonial, enquanto a custódia representa a posição consolidada dos investimentos em 30/09/2026. As movimentações financeiras (NNM) foram simuladas separadamente, não havendo uma reconciliação histórica entre captação, rentabilidade e evolução patrimonial.

As receitas apresentadas na DRE representam o desempenho financeiro dos exercícios simulados, enquanto as projeções de receita utilizam o patrimônio custodiado e as respectivas taxas de remuneração na data de referência.

### Estrutura do relatório

A página Início apresenta o projeto e dá acesso ao Executivo. O menu superior permite navegar entre oito páginas analíticas, da visão institucional ao atendimento individual.


**[Acessar Dashboard Interativo no Power BI (Online)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)**

![Página inicial do WealthTech](../images/00_inicio.png)

| Página | Nível de análise |
| --- | --- |
| Executivo | Estratégico e institucional |
| Comercial | Gerencial, canal, mesa e assessor |
| Carteira | Gestão patrimonial, classe, risco e cliente |
| CRM Estratégico | Inteligência comercial e gestão de relacionamento |
| CRM Central de Ação | Gestão operacional e priorização de contatos |
| Cliente 360º | Individual, com drill-through |
| NPS | Gerencial, experiência do cliente |
| Fee-Based | Estratégico e gerencial, simulação de receita |

### Indicadores de negócio

| Indicador | Definição utilizada |
| --- | --- |
| AUM (Assets Under Management) | Patrimônio sob gestão; saldo de fechamento na série comercial e valor de mercado na custódia. |
| NNM (Net New Money) | Entradas menos saídas de recursos no período. |
| DRE | Receita bruta menos deduções, repasses, despesas e demais rubricas até o lucro líquido. |
| Margem EBITDA / líquida | EBITDA ou lucro líquido dividido pela receita líquida. |
| ROA comercial (Return on Assets) | receita comercial anualizada dividida pelo AUM médio mensal do período. Mede a eficiência da monetização do patrimônio sob gestão, e não a rentabilidade dos investimentos dos clientes. |
| Rentabilidade acumulada | Resultado dos investimentos dividido pelo capital aplicado. |
| Yield estimado | Receita anual estimada dividida pelo patrimônio alocado. |
| NPS | Percentual de promotores (9–10) menos percentual de detratores (0–6); neutros (7–8) integram a base de respostas. |
| Share of Wallet | Participação do patrimônio interno no patrimônio total conhecido dos clientes com Open Finance. |

Os indicadores respeitam a natureza de cada informação. Receitas, despesas e movimentações financeiras são acumuladas ao longo do período selecionado, enquanto o patrimônio representa o saldo da última competência disponível. Margens e indicadores de desempenho são recalculados conforme os valores e filtros do período analisado.

Os critérios de elegibilidade comercial, pesos dos scores de CRM, limites de desvio de alocação e taxas de remuneração foram definidos de acordo com as regras de negócio da instituição simulada.

## 2. Modelo semântico

O modelo reúne dimensões de clientes, produtos, assessores, calendário e Research, além de tabelas fato e views SQL. A `Dim_Calendario`, criada em DAX com `CALENDAR` e `ADDCOLUMNS`, contém datas diárias de 01/01/2016 a 31/12/2026 e campos de ano, mês, trimestre e semestre.

As medidas têm nomes descritivos e unidades identificadas quando necessário (`%`, `R$`, `p.p.`). Os nomes técnicos das tabelas e colunas são preservados.

As dimensões organizam os filtros de cliente, assessor, produto e período. Tabelas auxiliares desconectadas dão suporte à matriz da DRE, à comparação de alocação, às zonas de NPS e à simulação Fee-Based. A camada SQL concentra as regras de negócio; o DAX complementa a agregação e a interação dos visuais.

O modelo prioriza a reutilização de dimensões compartilhadas e medidas dinâmicas, evitando a importação de agregações redundantes. As views SQL foram selecionadas de acordo com as necessidades analíticas dos dashboards e suas dependências de processamento.

Para facilitar a compreensão da arquitetura, o modelo semântico é apresentado em uma visão completa e em dois diagramas complementares, organizados por domínio de negócio: Executivo e Comercial, e Patrimonial e CRM. Essa divisão é exclusivamente visual, preservando os relacionamentos e as dimensões compartilhadas do modelo integrado.

![Modelo semântico completo](../images/01_modelo_semantico.png)

![Modelo semântico Executivo e Comercial](../images/01a_modelo_executivo_comercial.png)

![Modelo semântico Patrimonial e CRM](../images/01b_modelo_patrimonial_crm.png)

### Colunas calculadas da Dim_Clientes

| Coluna | Regra | Uso |
| --- | --- | --- |
| `Modelo_Remuneracao` | Termo assinado = 1: Fee-Based; demais: Rebate | Matriz da Carteira |
| `Open Finance - Exibição` | `open_finance_ativo` = 1: Sim; demais: Não | Exibição cadastral |
| `Suitability - Exibição` | `suitability_vencido` = 1: Sim; demais: Não | Exibição de vencimento |
| `Termo CVM - Exibição` | `termo_cvm179_assinado` = 1: Sim; demais: Não | Exibição cadastral |

O modelo utiliza o termo como marcador de adesão por premissa da simulação, não como equivalência regulatória. Em Suitability, Sim significa vencido.

## 3. Executivo & Financeiro

**Nível de análise:** Estratégico — diretoria e gestão financeira.

### Objetivo e filtros

Acompanhar a DRE gerencial, a evolução do patrimônio sob gestão e a rentabilidade da operação.

**Recortes:** Ano, trimestre e mês de referência. Visão consolidada da instituição, sem detalhamento por assessor.


![Dashboard Executivo e Financeiro](../images/02_executivo.png)


### Fontes de dados

| Fonte | Granularidade | Uso na página |
| --- | --- | --- |
| `Fato_DRE` | Rubrica por competência mensal | Origem da DRE e composição das receitas de rebate, fee-based e corretagem/campanha. |
| `vw_dre_gerencial_mensal` | Uma linha por mês | AUM, receitas, despesas, resultados, margens, matriz e waterfall. |
| `Dim_Calendario` | Uma linha por dia | Filtros e agrupamentos mensais, trimestrais e anuais. |
| `dMascara_DRE` | Uma linha por rubrica ou subtotal | Ordenação e estrutura de apresentação da DRE. |

A view mensal consolida as rubricas da `Fato_DRE`. A receita líquida deduz os impostos e deduções sobre faturamento. Após os repasses comerciais e as despesas operacionais, chega-se ao EBITDA; depreciação e amortização, resultado financeiro e imposto sobre lucro completam a apuração do lucro líquido. No Power Query, `mes_referencia` (texto `YYYY-MM`) deu origem a `data_mes` (data, primeiro dia do mês) e `IdAnoMes` (inteiro `YYYYMM`). Exemplo: `2025-01` → `01/01/2025` e `202501`. Isso permite relacionar a competência ao calendário e ordenar os períodos.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `Receita Bruta` | Soma da receita bruta da DRE. |
| `Receita Líquida` | Receita após deduções e impostos diretos. |
| `EBITDA` | Resultado antes de juros, impostos sobre o lucro, depreciação e amortização. |
| `Lucro Líquido` | Soma do resultado final da DRE. |
| `Margem EBITDA %` | EBITDA / receita líquida. |
| `Margem Líquida %` | Lucro líquido / receita líquida. |
| `AUM Total` | Último saldo disponível até a data de referência. |
| `Deduções e Impostos`, `Repasse Comercial`, `OPEX` | Soma das respectivas rubricas da view mensal. |
| `Depreciação e Amortização`, `Resultado Financeiro`, `Imposto sobre Lucro` | Soma das respectivas rubricas da view mensal. |
| `Receita Corretagem e Campanha DRE`, `Receita Rebate DRE`, `Receita Fee-Based DRE` | Soma de `Fato_DRE[valor]` filtrada pela rubrica correspondente. |
| `Valor DRE Matriz` | Retorna o valor da rubrica ou subtotal selecionado. |
| `Valor DRE Waterfall` | Retorna os movimentos financeiros, excluindo subtotais. |

As medidas MoM comparam os dois últimos meses de referência. As medidas YoY de receitas, resultados e margens comparam períodos equivalentes e ficam vazias quando mais de um ano está no contexto. O AUM compara saldos de fechamento, inclusive em Todos. As margens são calculadas sobre os totais e suas diferenças são expressas em pontos percentuais.

### Medidas por visual

| Cartão | Medida principal | MoM | YoY |
| --- | --- | --- | --- |
| Receita Bruta | `Receita Bruta` | `Receita Bruta MoM %` | `Receita Bruta YoY %` |
| EBITDA | `EBITDA` | `EBITDA MoM %` | `EBITDA YoY %` |
| Margem EBITDA | `Margem EBITDA %` | `Margem EBITDA MoM p.p.` | `Margem EBITDA YoY p.p.` |
| Margem Líquida | `Margem Líquida %` | `Margem Líquida MoM p.p.` | `Margem Líquida YoY p.p.` |
| Lucro Líquido | `Lucro Líquido` | `Lucro Líquido MoM %` | `Lucro Líquido YoY %` |
| AUM | `AUM Total` | `AUM MoM %` | `AUM YoY %` |

Fonte dos cartões: `vw_dre_gerencial_mensal` e `Dim_Calendario`.

| Visual | Agrupamento | Medidas | Fonte |
| --- | --- | --- | --- |
| Evolução dos resultados financeiros | Mês | `Receita Bruta`, `EBITDA`, `Lucro Líquido` | `vw_dre_gerencial_mensal` |
| Resultado trimestral | Ano e trimestre | `EBITDA`, `Lucro Líquido` | `vw_dre_gerencial_mensal` |
| Composição do resultado (waterfall) | Rubrica da DRE | `Valor DRE Waterfall` | `dMascara_DRE`, `vw_dre_gerencial_mensal` |
| Matriz DRE | Rubrica, ano e trimestre | `Valor DRE Matriz` | `dMascara_DRE`, `vw_dre_gerencial_mensal` |
| Evolução e mix de receitas | Mês | `Receita Corretagem e Campanha DRE`, `Receita Rebate DRE`, `Receita Fee-Based DRE` | `Fato_DRE` |

### Exemplos DAX

#### AUM de fechamento

```dax
AUM Total =
VAR _UltimaDataComAUM =
    CALCULATE(
        MAX(vw_dre_gerencial_mensal[data_mes]),
        REMOVEFILTERS(Dim_Calendario),
        vw_dre_gerencial_mensal[data_mes] <= MAX(Dim_Calendario[Date])
    )
RETURN
    CALCULATE(
        SUM(vw_dre_gerencial_mensal[aum_total_custodia]),
        REMOVEFILTERS(Dim_Calendario),
        vw_dre_gerencial_mensal[data_mes] = _UltimaDataComAUM
    )
```

O patrimônio é um saldo, não um fluxo. A medida localiza a última competência disponível até a data selecionada e soma apenas essa posição.

#### Comparação mensal

```dax
Receita Bruta MoM % =
VAR _Data = MAX(Dim_Calendario[Date])
VAR _Atual =
    CALCULATE(
        [Receita Bruta],
        REMOVEFILTERS(Dim_Calendario),
        DATESBETWEEN(
            Dim_Calendario[Date],
            DATE(YEAR(_Data), MONTH(_Data), 1),
            EOMONTH(_Data, 0)
        )
    )
VAR _Anterior =
    CALCULATE(
        [Receita Bruta],
        REMOVEFILTERS(Dim_Calendario),
        DATESBETWEEN(
            Dim_Calendario[Date],
            EOMONTH(_Data, -2) + 1,
            EOMONTH(_Data, -1)
        )
    )
RETURN
    IF(
        ISBLANK(_Atual) || ISBLANK(_Anterior) || _Anterior = 0,
        BLANK(),
        DIVIDE(_Atual - _Anterior, _Anterior)
    )
```

A medida delimita o último mês e o anterior, independentemente do intervalo original do filtro. Retorna a variação relativa quando ambos possuem dados e a base anterior é diferente de zero.

#### Comparação anual de margem

```dax
Margem Líquida YoY p.p. =
VAR _Atual = [Margem Líquida %]
VAR _Anterior =
    CALCULATE(
        [Margem Líquida %],
        SAMEPERIODLASTYEAR(Dim_Calendario[Date])
    )
RETURN
    IF(
        NOT HASONEVALUE(Dim_Calendario[Ano]) ||
        ISBLANK(_Atual) ||
        ISBLANK(_Anterior),
        BLANK(),
        _Atual - _Anterior
    )
```

`SAMEPERIODLASTYEAR` recupera o período equivalente do ano anterior. `HASONEVALUE` impede a comparação de vários anos acumulados com um histórico parcial. A subtração retorna a diferença entre as margens.

#### Máscara da DRE, matriz e waterfall

A `dMascara_DRE` foi criada com `DATATABLE`: 13 linhas, com os campos `Ordem`, `Linha_DRE` e `Tipo`. A tabela organiza a apresentação das rubricas sem duplicar valores financeiros.

```dax
Valor DRE Matriz =
VAR _Linha = SELECTEDVALUE(dMascara_DRE[Ordem])
RETURN SWITCH(_Linha,
    1, SUM('vw_dre_gerencial_mensal'[receita_bruta_total]),
    2, SUM('vw_dre_gerencial_mensal'[deducoes_impostos]),
    3, SUM('vw_dre_gerencial_mensal'[receita_liquida]),
    4, SUM('vw_dre_gerencial_mensal'[repasse_comercial]),
    5, SUM('vw_dre_gerencial_mensal'[receita_liquida_retida]),
    6, SUM('vw_dre_gerencial_mensal'[despesas_operacionais]),
    7, SUM('vw_dre_gerencial_mensal'[ebitda]),
    8, SUM('vw_dre_gerencial_mensal'[depreciacao_amortizacao]),
    9, SUM('vw_dre_gerencial_mensal'[ebit]),
    10, SUM('vw_dre_gerencial_mensal'[resultado_financeiro]),
    11, SUM('vw_dre_gerencial_mensal'[lair]),
    12, SUM('vw_dre_gerencial_mensal'[imposto_sobre_lucro]),
    13, SUM('vw_dre_gerencial_mensal'[lucro_liquido]),
    BLANK())
```

A matriz utiliza `SELECTEDVALUE` e `SWITCH` para exibir o valor da rubrica, incluindo os subtotais.

```dax
Valor DRE Waterfall =
VAR _Linha = SELECTEDVALUE(dMascara_DRE[Ordem])
RETURN SWITCH(_Linha,
    1, [Receita Bruta],
    2, -ABS([Deduções e Impostos]),
    3, BLANK(),
    4, -ABS([Repasse Comercial]),
    5, BLANK(),
    6, -ABS([OPEX]),
    7, BLANK(),
    8, -ABS([Depreciação e Amortização]),
    9, BLANK(),
    10, [Resultado Financeiro],
    11, BLANK(),
    12, -ABS([Imposto sobre Lucro]),
    13, BLANK(),
    BLANK())
```

No waterfall, os subtotais retornam vazio para não serem somados novamente. As despesas reduzem o resultado e o resultado financeiro conserva seu sinal. O total acumulado representa o lucro líquido.

### Resultados

A comparação considera os exercícios completos de 2025 e 2026.

| Indicador | Todos | 2026 | YoY 2026 |
| --- | ---: | ---: | ---: |
| Receita Bruta | R$ 68,10 Mi | R$ 36,45 Mi | +15,19% |
| EBITDA | R$ 25,73 Mi | R$ 13,98 Mi | +19,05% |
| Lucro Líquido | R$ 17,54 Mi | R$ 9,43 Mi | +16,15% |
| Margem EBITDA | 41,63% | 42,26% | +1,4 p.p. |
| Margem Líquida | 28,38% | 28,49% | +0,2 p.p. |
| AUM de fechamento | R$ 5,95 Bi | R$ 5,95 Bi | +21,43% |

O EBITDA cresceu mais que a receita bruta, acompanhado de melhora na margem operacional. O painel permite acompanhar essa evolução e investigar a composição das receitas e despesas.

## 4. Comercial & Performance de Assessor

**Nível de análise:** Gerencial — gestão comercial.

### Objetivo e filtros

Acompanhar captação, receitas e metas de campanha por canal, segmento e assessor. A matriz reúne também indicadores de relacionamento e patrimônio externo.

**Recortes:** Canal, mesa/segmento, assessor e período (ano, trimestre e mês). Permite comparar o desempenho consolidado e detalhar a contribuição de cada equipe.


![Dashboard Comercial](../images/03_comercial.png)

### Fontes de dados

| Fonte | Granularidade | Uso na página |
| --- | --- | --- |
| `vw_performance_comercial` | Registro mensal por assessor | AUM, receitas, metas, mix de receitas e ROA comercial. |
| `vw_nnm` | Registro de movimentação líquida por cliente e competência | Captação líquida, evolução por canal e ranking de assessores. |
| `vw_nps_assessor` | Uma resposta de pesquisa | NPS e quantidade de respostas. |
| `vw_share_of_wallet` | Um cliente com Open Finance ativo | Patrimônio interno e externo, adesão e Share of Wallet. |
| `Dim_Clientes` | Um cliente | Abertura de contas e população de referência para adesão ao Open Finance. |
| `Dim_Assessores_Canais` | Um assessor ou mesa | Segmentação por canal, segmento da mesa e assessor. |
| `Dim_Calendario` | Um dia | Filtros e agrupamentos temporais. |

As fontes SQL são `Fato_Comercial_Mensal`, `Fato_Performance_Comercial`, `Fato_NPS`, `Fato_Open_Finance`, `vw_patrimonio_consolidado_cliente` e as dimensões cadastrais. As medidas de receita comercial são separadas das medidas DRE porque possuem granularidade por assessor e mês.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `AUM Comercial Total` | Soma do patrimônio dos assessores na última competência disponível. |
| `NNM Líquido` | Soma da captação líquida, incluindo entradas e saídas. |
| `NNM MoM R$`, `NNM YoY R$` | Diferença em reais entre períodos comparáveis, sem divisão pelo NNM anterior. |
| `Receita Comercial Total` | Soma da receita bruta por assessor. |
| `Receita Campanha Comercial`, `Receita Rebate Comercial`, `Receita Fee-Based Comercial` | Soma da receita de cada modalidade. |
| `Meta Campanha Total` | Soma das metas de campanha. |
| `Atingimento Meta Campanha %` | Receita de campanha / meta de campanha. |
| `Desvio Meta Campanha R$` | Receita de campanha menos meta. |
| `AUM Comercial Médio` | Média dos saldos mensais consolidados. |
| `ROA Carteira %` | Receita anualizada / AUM médio mensal. É um yield comercial, não o ROA contábil. |
| `Participação Fee-Based %` | Receita Fee-Based / receita comercial total. |
| `Contas Abertas no Período` | Clientes distintos pela data de abertura, de 01/01/2025 a 30/09/2026. |
| `Contas Abertas MoM %`, `Contas Abertas YoY %` | Variação nas aberturas entre intervalos comparáveis. |
| `NPS Total Respostas` | Contagem de respostas com nota válida de 0 a 10. |
| `NPS Score` | Diferença entre as proporções de promotores e detratores, multiplicada por 100. |
| `AUM Interno Open Finance`, `AUM Externo - Cliente` | Soma dos saldos internos e externos dos clientes com Open Finance ativo. |
| `Open Finance Adesão %` | Clientes com consentimento ativo / total de clientes. |
| `Share of Wallet %` | Patrimônio interno / patrimônio total conhecido dos clientes com Open Finance. |

As comparações MoM e YoY seguem a lógica do Executivo para receita e AUM. O ROA utiliza diferenças em pontos percentuais, exibidas com duas casas decimais. O NNM usa reais porque pode assumir valores negativos ou próximos de zero. O YoY de contas abertas desloca o intervalo em 12 meses e pode ser calculado em Todos, pois existe histórico cadastral anterior a 2025.

### Medidas por visual

| Cartão | Medida principal | MoM / referência | YoY |
| --- | --- | --- | --- |
| AUM Comercial | `AUM Comercial Total` | `AUM Comercial MoM %` | `AUM Comercial YoY %` |
| NNM Líquido | `NNM Líquido` | `NNM MoM R$` | `NNM YoY R$` |
| Receita Comercial | `Receita Comercial Total` | `Receita Comercial MoM %` | `Receita Comercial YoY %` |
| Atingimento de Meta | `Atingimento Meta Campanha %` | `Desvio Meta Campanha R$` | — |
| ROA Carteira | `ROA Carteira %` | `ROA Carteira MoM p.p.` | `ROA Carteira YoY p.p.` |
| Contas Abertas | `Contas Abertas no Período` | `Contas Abertas MoM %` | `Contas Abertas YoY %` |

| Visual | Agrupamento | Medidas | Fonte |
| --- | --- | --- | --- |
| Evolução mensal do NNM por canal | Mês e canal | `NNM Líquido` | `vw_nnm` |
| Evolução do mix de receita comercial | Mês; colunas empilhadas a 100% | `Receita Campanha Comercial`, `Receita Rebate Comercial`, `Receita Fee-Based Comercial` | `vw_performance_comercial` |
| Top 10 assessores por captação líquida | Assessor, ordenado por NNM | `NNM Líquido` | `vw_nnm` |
| Matriz de desempenho comercial | Segmento da mesa e assessor | Indicadores de patrimônio, NNM, receitas, ROA, Fee-Based, metas, NPS, contas e Open Finance | Múltiplas fontes |

#### Matriz por assessor

| Coluna exibida | Medida DAX | Fonte / comportamento temporal |
| --- | --- | --- |
| AUM | `AUM Comercial Total` | `vw_performance_comercial`; fechamento |
| NNM | `NNM Líquido` | `vw_nnm`; soma no período |
| Receita | `Receita Comercial Total` | `vw_performance_comercial`; soma no período |
| ROA | `ROA Carteira %` | Receita anualizada / AUM médio mensal |
| % Fee-Based | `Participação Fee-Based %` | Receita Fee-Based / receita comercial |
| Rec. Camp. | `Receita Campanha Comercial` | `vw_performance_comercial`; soma |
| Meta Camp. | `Meta Campanha Total` | `vw_performance_comercial`; soma |
| % Meta | `Atingimento Meta Campanha %` | Razão realizado / meta |
| Desvio Meta | `Desvio Meta Campanha R$` | Realizado - meta |
| NPS | `NPS Score` | `vw_nps_assessor`; diferença de proporções |
| Resp. NPS | `NPS Total Respostas` | `vw_nps_assessor`; respostas válidas |
| Novas Contas | `Contas Abertas no Período` | `Dim_Clientes`; contagem distinta em intervalo |
| AUM Ext. | `AUM Externo - Cliente` | `vw_share_of_wallet`; snapshot |
| Open Finance Ativo | `Open Finance Adesão %` | `vw_share_of_wallet` / `Dim_Clientes`; snapshot |
| SoW % | `Share of Wallet %` | `vw_share_of_wallet`; razão dos saldos agregados |

Os filtros de canal, segmento e assessor utilizam `Dim_Assessores_Canais`. O período utiliza `Dim_Calendario`. Os indicadores de participação e eficiência são recalculados nos totais, não somados. A medida de AUM externo também é utilizada no Cliente 360º.

### Exemplos DAX

#### AUM Comercial

```dax
AUM Comercial Total =
VAR _UltimaData = MAX(vw_performance_comercial[data_mes])
RETURN
    CALCULATE(
        SUM(vw_performance_comercial[aum_mensal]),
        vw_performance_comercial[data_mes] = _UltimaData
    )
```

`MAX` identifica a última competência disponível. `CALCULATE` restringe a soma do AUM a esse mês, mantendo os filtros de canal, segmento e assessor.

#### NNM anual

```dax
NNM YoY R$ =
VAR _Atual = [NNM Líquido]
VAR _Anterior =
    CALCULATE(
        [NNM Líquido],
        SAMEPERIODLASTYEAR(Dim_Calendario[Date])
    )
RETURN
    IF(
        NOT HASONEVALUE(Dim_Calendario[Ano]) ||
        ISBLANK(_Atual) || ISBLANK(_Anterior),
        BLANK(),
        _Atual - _Anterior
    )
```

Compara a captação líquida do período com o equivalente do ano anterior. Se houver mais de um ano selecionado ou faltar informação, retorna vazio.

#### ROA Carteira

```dax
AUM Comercial Médio =
AVERAGEX(
    VALUES(vw_performance_comercial[data_mes]),
    [AUM Comercial Total]
)

ROA Carteira % =
VAR _Meses = DISTINCTCOUNT(vw_performance_comercial[data_mes])
VAR _ReceitaAnualizada = DIVIDE([Receita Comercial Total], _Meses) * 12
RETURN
    DIVIDE(_ReceitaAnualizada, [AUM Comercial Médio])
```

`VALUES` retorna os meses distintos e `AVERAGEX` calcula o AUM de fechamento de cada mês antes de tirar a média. Isso evita calcular uma média simples dos patrimônios individuais dos assessores. O `DISTINCTCOUNT` conta as competências com dados; a receita média mensal é multiplicada por 12 e dividida pelo AUM médio. Assim, a monetização é comparável entre períodos de durações diferentes.

#### Abertura de contas

```dax
Contas Abertas no Período =
VAR DataInicial =
    MAX(COALESCE(MIN('Dim_Calendario'[Date]), DATE(2025, 1, 1)), DATE(2025, 1, 1))
VAR DataFinal =
    MIN(COALESCE(MAX('Dim_Calendario'[Date]), DATE(2026, 9, 30)), DATE(2026, 9, 30))
RETURN
    IF(
        DataInicial > DataFinal,
        0,
        CALCULATE(
            DISTINCTCOUNT('Dim_Clientes'[id_cliente]),
            REMOVEFILTERS('Dim_Calendario'),
            'Dim_Clientes'[dt_abertura_conta] >= DataInicial &&
            'Dim_Clientes'[dt_abertura_conta] <= DataFinal
        ) + 0
    )
```

A contagem utiliza a data de abertura do cadastro e limita o intervalo à cobertura da base. O filtro do calendário é removido durante a contagem para aplicar os limites diretamente à dimensão de clientes.

#### Share of Wallet

```dax
Share of Wallet % =
DIVIDE(
    [AUM Interno Open Finance],
    [AUM Interno Open Finance] + [AUM Externo - Cliente]
)
```

Os dois saldos vêm da mesma view de Open Finance. A divisão dos valores agregados evita distorções de uma média simples das participações individuais.

### Resultados

| Indicador | 2025 | 2026 | Consolidado (2025–2026) |
| --- | ---: | ---: | ---: |
| AUM de fechamento | R$ 4,90 Bi | R$ 5,95 Bi | R$ 5,95 Bi |
| NNM | R$ 750,75 Mi | R$ 746,91 Mi | R$ 1,50 Bi |
| Receita comercial | R$ 31,65 Mi | R$ 36,45 Mi | R$ 68,10 Mi |
| Atingimento de meta de campanha | 89,16% | 87,59% | 88,37% |
| Desvio de meta | -R$ 1,78 Mi | -R$ 2,03 Mi | -R$ 3,81 Mi |
| ROA Carteira | 0,70% | 0,67% | 0,68% |
| Participação Fee-Based | 16,81% | 24,63% | 21,0% |
| Contas abertas | 927 | 408 | 1.335 |
| NPS | 39,78 | 39,83 | 39,81 |
| Respostas NPS | 1.282 | 1.200 | 2.482 |
| Adesão Open Finance | — | 39,34% | 39,34% |
| Share of Wallet | — | 39,4% | 39,4% |

### Análise do desempenho comercial

De 2025 para 2026, o patrimônio sob gestão cresceu 21,43%, enquanto a receita comercial aumentou 15,19%. A captação líquida permaneceu relativamente estável, com uma redução de apenas 0,51%, equivalente a R$ 3,84 milhões.

Apesar do crescimento da receita, o ROA comercial passou de 0,70% para 0,67%, indicando que o patrimônio médio sob gestão cresceu proporcionalmente mais do que a receita comercial. O indicador complementa a análise de crescimento da operação ao demonstrar sua eficiência na monetização do patrimônio.

A composição das receitas também apresentou mudanças relevantes. A participação do Fee-Based avançou de 16,81% para 24,63%, representando um aumento de 7,82 pontos percentuais e uma maior representatividade das receitas associadas a esse modelo de remuneração.

As metas de campanha permaneceram constantes entre os exercícios, com redução do percentual de atingimento de 89,15% para 87,59%. Esse resultado evidencia uma oportunidade de melhoria no desempenho comercial, mesmo diante da expansão do patrimônio e da receita total.

A adesão ao Open Finance alcançou 39,34% da base de clientes, enquanto o Share of Wallet foi de 39,4% entre os clientes com informações disponíveis. Esses indicadores auxiliam na identificação de oportunidades de ampliação do relacionamento comercial e internalização de recursos mantidos em outras instituições.

### Contexto da simulação

A série comercial foi construída em Python utilizando o patrimônio atualizado como referência, com taxas de crescimento mensal simuladas, efeitos de sazonalidade e diferentes critérios de geração de receita.

As receitas de Fee-Based e Rebate acompanham a evolução patrimonial e as respectivas taxas de remuneração, enquanto as metas de campanha seguem parâmetros definidos por segmento. O aumento da participação do Fee-Based faz parte das premissas de evolução do modelo de negócio simulado.

A evolução patrimonial e as movimentações financeiras (NNM) possuem premissas próprias de geração, permitindo analisar separadamente o crescimento do patrimônio e o desempenho da captação líquida.

Os indicadores de Open Finance e Share of Wallet representam a posição de setembro de 2026, enquanto a abertura de contas possui cobertura até essa mesma data.

### Destaques por assessor — 2026

| Indicador | Destaques |
| --- | --- |
| Captação líquida | Beatriz Alencar: R$ 159,02 Mi; Roberto Camargo: R$ 150,65 Mi; Carlos Souza: R$ 140,15 Mi. |
| Receita comercial | Beatriz Alencar: R$ 4,09 Mi; Roberto Camargo: R$ 3,99 Mi; Eduardo Prado: R$ 3,80 Mi. |
| Atingimento de campanha | Carlos Souza: 106,11%; Apex Partners: 105,63%; João Silva: 104,87%. |
| Atenção às metas | Fernando Dias: 61,77%; Mesa Bot 02: 61,34%. |

O ranking de captação e receita favorece carteiras maiores. A comparação de atingimento de metas e ROA ajuda a avaliar o desempenho dentro do contexto de cada segmento. As metas são de campanha comercial, não de faturamento total. 

## 5. Carteira, Risco & Rentabilidade

**Nível de análise:** Gerencial — gestão patrimonial e risco.

### Objetivo e filtros

Analisar o patrimônio custodiado, a concentração por setor e risco, a valorização dos investimentos e a receita anual estimada da carteira.

**Recortes:** Mesa/segmento, assessor e código de cliente. A composição pode ser analisada por classe de ativo, setor, risco e perfil de investidor.

![Dashboard Carteira](../images/04_carteira.png)


### Fontes de dados

| Fonte | Granularidade | Uso na página |
| --- | --- | --- |
| `Fato_Custodia` | Posição individual de cliente e produto | AUM, clientes com saldo positivo, concentração e valorização por risco. |
| `vw_resultado_cliente` | Cliente e classe de ativo | Capital aplicado, resultado e rentabilidade acumulada. |
| `vw_receitas_fee_base` | Posição de custódia | Patrimônio alocado, receita estimada e yield. |
| `Dim_Clientes` | Cliente | Cadastro, perfil, modelo de remuneração e contagens. |
| `Dim_Produtos` | Produto | Setor, classe, risco e taxa de rebate. |
| `Dim_Assessores_Canais` | Assessor ou mesa | Filtros de segmento e assessor. |

A página utiliza a posição de custódia de setembro de 2026, não a série comercial mensal. A view de resultado agrega valores por cliente e classe; a view de receita mantém o detalhe de cada posição e aplica a taxa de remuneração correspondente.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `AUM Custodiado` | Soma do valor de mercado das posições, incluindo caixa. |
| `Total Clientes` | Contagem distinta na dimensão cadastral. |
| `Clientes com Custódia` | Clientes cujo saldo agregado é positivo. |
| `Clientes sem Custódia` | Total cadastral menos clientes com saldo positivo. |
| `Participação Setorial %` | AUM do setor / AUM de todos os setores no contexto. |
| `Resultado dos Investimentos R$` | Patrimônio atualizado menos capital aplicado. |
| `Capital Aplicado Carteira` | Soma do capital originalmente aplicado. |
| `Rentabilidade Carteira %` | Resultado dos investimentos / capital aplicado. |
| `Rentabilidade por Risco %` | Valorização sobre capital aplicado na posição, por nível de risco. |
| `Receita Anual Estimada` | Soma das receitas estimadas por posição. |
| `Yield Comercial Estimado %` | Receita anual estimada / patrimônio alocado na mesma view. |

A contagem sem custódia corresponde a clientes sem saldo patrimonial positivo. A rentabilidade é acumulada desde as aplicações, não anualizada nem ajustada a fluxos.

### Medidas por visual

| Visual | Agrupamento | Medidas | Fonte |
| --- | --- | --- | --- |
| Cartões patrimoniais e cadastrais | Contexto selecionado | `AUM Custodiado`, `Clientes com Custódia`, `Clientes sem Custódia`, `Total Clientes` | Custódia e clientes |
| Cartões de resultado e rentabilidade | Contexto selecionado | `Resultado dos Investimentos R$`, `Rentabilidade Carteira %` | `vw_resultado_cliente` |
| Cartões de receita e yield | Contexto selecionado | `Receita Anual Estimada`, `Yield Comercial Estimado %` | `vw_receitas_fee_base` |
| Top 10 setores | Setor | `Participação Setorial %` | Custódia e produtos |
| AUM por risco | Nível de risco | `AUM Custodiado` | Custódia e produtos |
| Variação patrimonial por risco | Nível de risco | `Rentabilidade por Risco %` | Custódia e produtos |
| Distribuição por perfil | Perfil de risco cadastral | `Total Clientes` | `Dim_Clientes` |
| Patrimônio × Yield por classe | Classe de ativo | `AUM Custodiado`, `Yield Comercial Estimado %` | Custódia, produtos e view de receita |
| Matriz | Cliente | AUM, resultado, rentabilidade, receita e yield; `Modelo_Remuneracao` | Clientes, custódia e views |

Filtros: Mesa / Segmento, Assessor e Código de Cliente. A classificação do modelo na matriz vem da coluna calculada `Dim_Clientes[Modelo_Remuneracao]`.

### Exemplos DAX

#### Clientes com saldo positivo

```dax
Clientes com Custódia =
COUNTROWS(
    FILTER(VALUES(Fato_Custodia[id_cliente]), [AUM Custodiado] > 0)
) + 0
```

`VALUES` retorna os clientes distintos; `FILTER` avalia a medida de AUM para cada cliente e `COUNTROWS` conta apenas aqueles com patrimônio positivo.

#### Concentração setorial

```dax
Participação Setorial % =
DIVIDE(
    [AUM Custodiado],
    CALCULATE([AUM Custodiado], REMOVEFILTERS(Dim_Produtos[setor]))
)
```

O denominador remove o setor, mantendo os demais filtros. O Top 10 não precisa somar 100%.

#### Yield estimado

```dax
Yield Comercial Estimado % =
DIVIDE([Receita Anual Estimada], SUM(vw_receitas_fee_base[patrimonio_alocado]))
```

A taxa é ponderada pelo patrimônio. A receita Fee-Based considera 0,65% a.a. sobre todo o saldo custodiado, inclusive conta corrente, conforme contrato fictício. No Rebate, aplica-se a taxa do produto.

### Resultados

| Indicador | Resultado |
| --- | ---: |
| Capital aplicado | R$ 4.891.410.597,02 |
| AUM custodiado | R$ 6.120.736.333,45 |
| Resultado dos investimentos | R$ 1.229.325.736,43 |
| Rentabilidade acumulada | 25,1323% |
| Clientes com / sem custódia | 4.751 / 249 |
| Receita anual estimada | R$ 24.602.447,83 |
| Yield estimado | 0,4020% |

| Modelo | Clientes com custódia | AUM | Receita estimada | Yield |
| --- | ---: | ---: | ---: | ---: |
| Fee-Based | 550 | R$ 1,713 Bi | R$ 11,135 Mi | 0,65% |
| Rebate | 4.201 | R$ 4,408 Bi | R$ 13,467 Mi | 0,3055% |

Os clientes Fee-Based representam 11,58% dos clientes com custódia, 27,99% do patrimônio e 45,26% da receita estimada. O yield é aproximadamente 2,13 vezes o do Rebate. A seleção inicial de clientes com patrimônio base a partir de R$ 500 mil influencia o ticket médio; não há evidência de que a adesão tenha causado aumento patrimonial.

O saldo em conta de clientes Fee-Based é de R$ 84,41 milhões e gera R$ 548,63 mil anuais estimados. Já o saldo de R$ 208,35 milhões dos clientes Rebate não gera receita de distribuição na simulação. Essa diferença reflete as características dos dois modelos de remuneração adotados.

### Limitações

A rentabilidade acumulada reúne investimentos realizados em datas diferentes e não equivale a um retorno anual. A receita estimada mantém patrimônio e taxas constantes e não representa faturamento realizado ou lucro líquido.

## 6. CRM Estratégico

**Nível de análise:** Estratégico e gerencial — inteligência comercial.

### Objetivo e filtros

Identificar oportunidades de expansão do relacionamento, sinais de evasão e clientes que precisam de atendimento prioritário. O CRM combina o potencial comercial (Ataque), os riscos de relacionamento (Defesa) e alertas críticos independentes dos scores.

**Recortes:** Canal, mesa/segmento, assessor e código de cliente. Permite avaliar a distribuição dos riscos e oportunidades de toda a base ou de uma carteira específica.

![Dashboard CRM Estratégico](../images/05_crm_estrategico.png)

### Fontes de dados

| Fonte | Granularidade | Uso |
| --- | --- | --- |
| `vw_crm_score_global` | Cliente | Scores, contagem e motivos de alertas |
| `vw_crm_detalhamento_gatilhos` | Cliente, categoria e gatilho ativo | Frequência, pontos e bônus |
| `Dim_Clientes` | Cliente | Identificação, filtros e população de referência |
| `Dim_Assessores_Canais` | Assessor | Canal, segmento e responsável |
| `Fato_Custodia` | Posição de cliente e produto | Patrimônio atualizado |

O SQL reúne cinco pilares: relacionamento, compliance, Research/rebalanceamento, oportunidades de custódia e risco/evasão. A view global consolida uma linha por cliente; a view de detalhamento registra os gatilhos ativos e suas pontuações.


### Modelo de score e priorização de contatos

O modelo de CRM foi desenvolvido para transformar informações patrimoniais, comportamentais, comerciais e cadastrais em oportunidades de atuação para o assessor de investimentos.

A estratégia é organizada em dois eixos complementares: **Ataque**, voltado ao crescimento comercial, e **Defesa**, direcionado à retenção de clientes e à preservação do relacionamento. Uma terceira camada, composta pelos alertas críticos, identifica situações que demandam atenção prioritária.

Cada gatilho é representado por uma condição de ativação binária (0 ou 1) e recebe uma pontuação de acordo com sua relevância estratégica. Os scores são calculados pela soma dos pesos dos gatilhos ativos, incluindo pontuações adicionais para determinadas combinações de condições.

#### Score de Ataque — Crescimento e oportunidades comerciais

O Score de Ataque identifica clientes com potencial de captação, cross-sell, ampliação do relacionamento, conversão para Fee-Based e direcionamento de novas oportunidades de investimento.

| Gatilho | Pontos | Objetivo comercial |
| --- | ---: | --- |
| Liquidez ociosa em conta | 20 | Identificar recursos disponíveis para investimento. |
| Vencimento em até 60 dias | 15 | Antecipar oportunidades de reinvestimento e evitar a saída de recursos. |
| Exposição relevante em pós-fixados | 15 | Avaliar oportunidades de diversificação e realocação. |
| Elegibilidade Fee-Based | 10 | Identificar potenciais clientes para o modelo de remuneração recorrente. |
| Perfil arrojado subalocado | 10 | Avaliar oportunidades de diversificação alinhadas ao perfil do investidor. |
| Rebalanceamento conservador | 5 | Revisar a composição da carteira conforme as recomendações de Research. |
| Ausência de Open Finance | 5 | Ampliar o conhecimento sobre o patrimônio do cliente em outras instituições. |
| NPS promotor | 5 | Aproveitar a satisfação do cliente para fortalecer o relacionamento. |
| Aniversário | 5 | Estimular um contato personalizado. |
| Saldo negativo leve | 5 | Promover um contato consultivo para regularização da conta. |
| Ágio na marcação a mercado (MTM) | 3 | Avaliar oportunidades de realização de ganhos e realocação. |
| Rebalanceamento moderado ou arrojado | 3 | Revisar oportunidades de adequação da carteira. |
| Eficiência fiscal — IR de 15% | 2 | Avaliar alternativas de movimentação considerando a tributação aplicável. |
| Mesmo estado do assessor | 2 | Facilitar a aproximação comercial e o relacionamento presencial. |

**Bônus de Ataque**

Determinadas combinações recebem uma pontuação adicional por representarem oportunidades comerciais complementares.

| Combinação | Bônus | Justificativa |
| --- | ---: | --- |
| NPS promotor + ausência de Open Finance ou baixo Share of Wallet | 20 | Aproveitar um relacionamento com avaliação positiva para ampliar o conhecimento patrimonial ou identificar oportunidades de internalização de recursos. |
| Perfil arrojado subalocado + liquidez ociosa | 15 | Combinar disponibilidade de recursos com oportunidades de diversificação da carteira. |

Por exemplo, um cliente com liquidez ociosa (20 pontos), vencimentos próximos (15 pontos) e elegibilidade Fee-Based (10 pontos) acumula 45 pontos de Ataque, tornando-se prioritário para atuação comercial.

#### Score de Defesa — Retenção e prevenção de churn

O Score de Defesa identifica sinais de insatisfação, redução do relacionamento, inatividade e movimentações que podem indicar risco de evasão patrimonial ou perda do cliente.

Seu objetivo é permitir uma atuação preventiva, direcionando os esforços do assessor para situações que possam comprometer a continuidade do relacionamento.

| Gatilho | Pontos | Objetivo de retenção |
| --- | ---: | --- |
| NPS detrator | 20 | Identificar insatisfação e atuar na recuperação do relacionamento. |
| Saque expressivo de 5% ou mais | 20 | Investigar possíveis motivos de saída de recursos. |
| Ausência de contato entre 121 e 180 dias | 15 | Restabelecer o relacionamento com clientes pouco acompanhados. |
| Conta quase zerada | 15 | Identificar sinais de esvaziamento patrimonial. |
| Conta sem custódia | 15 | Avaliar possibilidades de reativação do cliente. |
| Queda mensal de AUM de 30% ou mais| 10 | Investigar reduções patrimoniais expressivas. |
| Concentração por classe superior a 70% | 10 | Avaliar riscos decorrentes da concentração da carteira. |
| Ausência de contato entre 61 e 120 dias | 5 | Prevenir o distanciamento do cliente. |
| NPS neutro | 5 | Identificar oportunidades de melhoria na experiência do cliente. |
| Share of Wallet inferior a 30% | 5 | Identificar baixa participação no patrimônio financeiro do cliente. |
| Deságio na marcação a mercado (MTM) | 5 | Orientar o cliente sobre as oscilações de seus investimentos. |

**Bônus de Defesa**

As combinações de gatilhos de Defesa recebem pesos adicionais quando diferentes sinais de risco ocorrem simultaneamente.

| Combinação | Bônus | Justificativa |
| --- | ---: | --- |
| NPS detrator + saque expressivo | 15 | Associação entre insatisfação e saída de recursos. |
| Conta quase zerada + ausência de contato acima de 120 dias | 20 | Redução patrimonial acompanhada de distanciamento no relacionamento. |
| Saldo negativo crítico + ausência de contato acima de 120 dias | 25 | Situação financeira que exige acompanhamento, agravada pela ausência de contato. |

Um cliente classificado como detrator (20 pontos), que realizou um saque expressivo (20 pontos), recebe mais 15 pontos pela combinação dos gatilhos, totalizando 55 pontos de Defesa e atingindo a faixa de atenção elevada.

#### Alertas críticos — Camada independente de urgência

Além dos scores de Ataque e Defesa, o modelo monitora seis ocorrências críticas que exigem acompanhamento específico do assessor.

| Alerta crítico | Objetivo do acompanhamento |
| --- | --- |
| Suitability vencido | Regularizar a atualização do perfil do investidor. |
| Exposição ao FGC acima do limite de referência | Avaliar a exposição patrimonial em relação aos critérios de cobertura considerados no modelo. |
| Abandono crítico — mais de 180 dias sem contato | Restabelecer o relacionamento com o cliente. |
| Desenquadramento conservador | Avaliar a adequação da carteira ao perfil de risco. |
| NPS detrator | Priorizar a recuperação da satisfação do cliente. |
| Saldo negativo crítico | Investigar e orientar a regularização do saldo em conta. |

Os alertas críticos não possuem pontuação adicional própria. Sua finalidade é destacar situações que exigem atenção independentemente da classificação estratégica do cliente.

Uma mesma condição pode contribuir para um score e também gerar um alerta crítico, como ocorre com o NPS detrator. Essas duas classificações cumprem funções distintas: uma contribui para a priorização estratégica e a outra sinaliza uma ocorrência crítica.

#### Régua de priorização

Os scores são classificados em três níveis de intensidade, com limites específicos para cada eixo.

| Intensidade | Score de Ataque | Score de Defesa |
| --- | ---: | ---: |
| Baixa | 0–39 | 0–19 |
| Moderada | 40–69 | 20–39 |
| Alta | 70 ou mais | 40 ou mais |

A atuação comercial torna-se prioritária a partir de 40 pontos de Ataque, enquanto a atuação preventiva de retenção começa a partir de 20 pontos de Defesa.

Os limites foram definidos de forma independente para refletir a natureza de cada estratégia e conferir maior sensibilidade aos sinais de risco de perda do cliente.

Os scores são indicadores acumulativos de priorização, podendo ultrapassar 100 pontos. Não representam percentuais, probabilidades de conversão comercial ou previsões estatísticas de churn.

#### Quadrantes estratégicos

A combinação dos scores de Ataque e Defesa permite classificar os clientes em quatro quadrantes estratégicos.

| Quadrante | Score de Ataque | Score de Defesa | Estratégia de atuação |
| --- | ---: | ---: | --- |
| Acompanhamento | Abaixo de 40 | Abaixo de 20 | Manter a rotina de relacionamento e monitoramento. |
| Crescimento | 40 ou mais | Abaixo de 20 | Priorizar captação, cross-sell e expansão do relacionamento. |
| Retenção | Abaixo de 40 | 20 ou mais | Priorizar ações preventivas de retenção e recuperação do relacionamento. |
| Prioridade Dupla | 40 ou mais | 20 ou mais | Conciliar a preservação do relacionamento com oportunidades comerciais. |

A classificação permite que o assessor organize sua carteira de clientes de acordo com diferentes necessidades de atuação, evitando que a priorização seja determinada exclusivamente pelo patrimônio sob gestão.

Os alertas críticos complementam essa classificação. Um cliente no quadrante Acompanhamento, por exemplo, ainda pode exigir uma atuação prioritária caso apresente alguma ocorrência crítica.

A metodologia foi implementada em SQL, centralizando as condições de ativação, os pesos e os bônus combinados. No Power BI, os scores são utilizados para segmentação estratégica, acompanhamento dos indicadores e organização da rotina comercial na Central de Ação.

Os pesos e limites representam regras de negócio da instituição simulada, definidas com base em critérios de relevância comercial, retenção, adequação patrimonial e relacionamento com o cliente.


![Matriz de priorização CRM com linhas de referência em 40 e 20](../images/05a_matriz_priorizacao.png)


### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `Clientes por Quadrante` | Clientes distintos no contexto do CRM |
| `Clientes por Gatilho` | Clientes distintos no detalhamento de cada gatilho |
| `Clientes Alertas Críticos` | Clientes com pelo menos um alerta |
| `Total Ocorrências Críticas` | Soma da quantidade de alertas por cliente |
| `Média Alertas Críticos Cliente` | Ocorrências / todos os clientes do contexto |
| `AUM Clientes Alertas Críticos` | Custódia dos clientes com pelo menos um alerta |
| `AUM Alertas Críticos %` | AUM com alertas / AUM custodiado |
| `Clientes Alertas Críticos %` | Clientes com alertas / clientes no contexto |
| `Score Médio Ataque`, `Score Médio Defesa` | Média dos scores originais |
| `Clientes Ataque 0-39`, `Clientes Ataque 40-69`, `Clientes Ataque 70+` | Contagem por intensidade de oportunidade |
| `Clientes Defesa 0-19`, `Clientes Defesa 20-39`, `Clientes Defesa 40+` | Contagem por intensidade de risco |
| `Clientes Ataque Prioritário`, `Clientes Defesa Prioritária` | Ataque ≥ 40 e Defesa ≥ 20, respectivamente |
| `Clientes Prioridade Dupla`, `Prioridade Dupla %` | Quantidade e participação de clientes de prioridade dupla, independentemente do filtro de quadrante |
| `Clientes Quadrante %` | Clientes no quadrante / clientes de todos os quadrantes, preservando os demais filtros |

### Medidas por visual

| Visual | Campos / medidas | Fonte |
| --- | --- | --- |
| AUM Custodiado | `AUM Custodiado` | `Fato_Custodia` |
| Clientes com alertas | `Clientes Alertas Críticos` | `vw_crm_score_global` |
| AUM com alertas | `AUM Clientes Alertas Críticos` | Score global, `Dim_Clientes`, custódia |
| % AUM com alertas | `AUM Alertas Críticos %` | Medidas de AUM |
| Média de alertas | `Média Alertas Críticos Cliente` | Score global |
| Scores médios | `Score Médio Ataque`, `Score Médio Defesa` | Score global |
| Faixas de Ataque | `Clientes Ataque 0-39`, `Clientes Ataque 40-69`, `Clientes Ataque 70+` | Score global |
| Faixas de Defesa | `Clientes Defesa 0-19`, `Clientes Defesa 20-39`, `Clientes Defesa 40+` | Score global |
| Oportunidades comerciais | `gatilho`, `Clientes por Gatilho`; categoria Ataque | Detalhamento |
| Sinais de risco e retenção | `gatilho`, `Clientes por Gatilho`; categoria Defesa | Detalhamento |
| Distribuição dos alertas | `gatilho`, `Clientes por Gatilho`; categoria Crítico | Detalhamento |
| Clientes por quadrante | `Quadrante_CRM`, `Clientes por Quadrante` | Score global |
| Matriz de priorização (dispersão) | X: `Score Médio Ataque`; Y: `Score Médio Defesa`; tamanho: `Clientes por Quadrante`; legenda: `Quadrante_CRM` | Score global |
| Segmentadores | Canal, assessor, mesa/segmento, código de cliente | `Dim_Assessores_Canais`, `Dim_Clientes` |

### Exemplos DAX

#### Patrimônio de clientes com alertas

```dax
AUM Clientes Alertas Críticos =
VAR _ClientesCriticos =
    CALCULATETABLE(
        VALUES(vw_crm_score_global[id_cliente]),
        vw_crm_score_global[qtd_alertas_criticos] > 0
    )
RETURN
    CALCULATE(
        [AUM Custodiado],
        KEEPFILTERS(TREATAS(_ClientesCriticos, Dim_Clientes[id_cliente]))
    )
```

`TREATAS` aplica os IDs de clientes críticos à dimensão de clientes. A custódia é somada uma única vez, mesmo que o cliente possua vários alertas.

#### Classificação dos quadrantes (coluna calculada)

```dax
Quadrante_CRM =
VAR Ataque = 'vw_crm_score_global'[score_ataque_total]
VAR Defesa = 'vw_crm_score_global'[score_defesa_total]
RETURN
    SWITCH(
        TRUE(),
        Ataque >= 40 && Defesa >= 20, "Prioridade Dupla",
        Ataque < 40 && Defesa >= 20, "Retenção",
        Ataque >= 40 && Defesa < 20, "Crescimento",
        "Acompanhamento"
    )
```

A classificação usa os scores originais. Alertas críticos são tratados separadamente e podem ocorrer em qualquer quadrante. A coluna `Situacao_Alerta_Critico` distingue clientes com e sem alertas. A matriz de dispersão utiliza as médias dos scores e o volume de clientes por quadrante, com linhas de referência em 40 e 20.

### Resultados

| Indicador | Resultado |
| --- | ---: |
| Clientes | 5.000 |
| Clientes com alertas críticos | 1.860 |
| Ocorrências críticas | 2.185 |
| Score médio de Ataque | 30,87 |
| Score médio de Defesa | 11,43 |

| Quadrante | Ataque | Defesa | Clientes | Participação |
| --- | --- | --- | ---: | ---: |
| Acompanhamento | < 40 | < 20 | 2.508 | 50,16% |
| Crescimento | ≥ 40 | < 20 | 1.429 | 28,58% |
| Retenção | < 40 | ≥ 20 | 874 | 17,48% |
| Prioridade Dupla | ≥ 40 | ≥ 20 | 189 | 3,78% |
| Total | — | — | 5.000 | 100% |

Acompanhamento mantém o monitoramento de rotina; Crescimento concentra oportunidades comerciais; Retenção prioriza sinais de risco; Prioridade Dupla reúne as duas dimensões.

| Alerta crítico | Clientes |
| --- | ---: |
| Suitability vencido | 887 |
| Exposição FGC (>250k) | 475 |
| Abandono crítico (>180 dias) | 287 |
| Desenquadramento conservador | 247 |
| NPS detrator | 214 |
| Saldo negativo crítico | 75 |
| Ocorrências totais | 2.185 |

Os 1.860 clientes com alertas representam 37,20% da base, mas concentram aproximadamente 51,6% do AUM (R$ 3,16 bilhões). Isso permite dimensionar a relevância patrimonial dos relacionamentos que exigem atenção, sem tratar todo esse saldo como perda provável. Os gatilhos podem se sobrepor; um cliente pode ter mais de um alerta.

### Escopo do CRM

Os scores orientam a priorização de contatos, não estimam probabilidades de churn ou vendas. A recência de atendimento utiliza a data de último contato cadastrada; não há histórico de interações por telefone, e-mail ou outros canais. A classificação de NPS no CRM utiliza a maior nota disponível por cliente na série de pesquisas, inclusive avaliações posteriores ao corte patrimonial. O modelo indica onde atuar, mas não acompanha a execução dos contatos ou seus resultados. Os limites de compliance e FGC são critérios da simulação, não uma avaliação regulatória individual.

## 7. CRM Central de Ação

**Nível de análise:** Operacional e gerencial — organização do atendimento.

### Objetivo e filtros

Transformar o diagnóstico do CRM Estratégico em uma fila de atendimento por cliente e em um radar de prioridades por assessor. Reutiliza as fontes e medidas da seção anterior.

**Recortes:** Canal, mesa/segmento, assessor, cliente, quadrante e situação de alerta crítico.


![Dashboard CRM Central de Ação](../images/06_crm_central_acao.png)


### Navegação e filtros

Os botões de Acompanhamento, Crescimento, Retenção, Prioridade Dupla e Todos utilizam indicadores (bookmarks) para alterar o segmentador de quadrante. O filtro de alertas utiliza `Situacao_Alerta_Critico`, com as opções Com alertas e Sem alertas. Os demais filtros selecionam canal, assessor, mesa/segmento e cliente.

| Visual | Medidas / campos |
| --- | --- |
| Total Clientes | `Clientes por Quadrante` |
| AUM Custodiado | `AUM Custodiado` (Carteira) |
| Clientes Alertas Críticos | `Clientes Alertas Críticos` |
| Régua de quadrantes | `Quadrante_CRM`, participação de clientes na régua de quadrantes |
| Radar de Prioridades | Segmento, assessor e indicadores de score e alertas |
| Fila de Clientes Priorizados | Cliente, patrimônio, assessor, quadrante, scores e motivos |

#### Radar por assessor

| Coluna do radar | Campo / medida |
| --- | --- |
| Segmento | `Dim_Assessores_Canais[segmento_mesa]` |
| Nome Assessor | `Dim_Assessores_Canais[nome]` |
| Clientes por Quadrante | `Clientes por Quadrante` |
| Score Médio Ataque | `Score Médio Ataque` |
| Score Médio Defesa | `Score Médio Defesa` |
| Qtd Prioridade Dupla | `Clientes Prioridade Dupla` |
| % Prioridade Dupla | `Prioridade Dupla %` |
| Qtd Alertas Críticos | `Clientes Alertas Críticos` |
| % Clientes com ≥ 1 Alerta Crítico | `Clientes Alertas Críticos %` |

#### Fila de atendimento

| Coluna da fila | Campo / medida |
| --- | --- |
| ID, Nome | `Dim_Clientes[id_cliente]`, `Dim_Clientes[nome_cliente]` |
| AUM | `AUM Custodiado` |
| ID Assessor, Nome Assessor | `Dim_Assessores_Canais[codigo_assessor]`, `[nome]` |
| Quadrante CRM | `vw_crm_score_global[Quadrante_CRM]` |
| Score Ataque, Score Defesa | `vw_crm_score_global[score_ataque_total]`, `[score_defesa_total]` |
| Qtd Alertas Críticos | Contagem de alertas por cliente (`qtd_alertas_criticos`) |
| Motivo Alerta Crítico | `vw_crm_score_global[alertas_criticos]` |
| Motivos de Ataque / Defesa | `vw_crm_score_global[motivos_ataque]`, `[motivos_defesa]` |

### Exemplo DAX — visão da carteira do assessor

```dax
Clientes Prioridade Dupla =
CALCULATE(
    [Clientes por Quadrante],
    REMOVEFILTERS(vw_crm_score_global[Quadrante_CRM]),
    vw_crm_score_global[Quadrante_CRM] = "Prioridade Dupla"
) + 0

Prioridade Dupla % =
DIVIDE(
    [Clientes Prioridade Dupla],
    CALCULATE(
        [Clientes por Quadrante],
        REMOVEFILTERS(vw_crm_score_global[Quadrante_CRM])
    )
)
```

A quantidade e o percentual de prioridade dupla ignoram o filtro de quadrante, mas preservam os demais filtros. Assim, o gestor pode consultar a fila de Acompanhamento e manter a referência de prioridade dupla do mesmo assessor. O restante dos indicadores acompanha o quadrante selecionado.

### Aplicação no negócio

Os 189 clientes classificados em Prioridade Dupla combinam oportunidade comercial e sinais de risco. Alertas críticos devem ser tratados independentemente dessa classificação. O gestor pode organizar os contatos por assessor, motivo e urgência, usando a análise individual do Cliente 360º para avaliar a ação adequada. O radar permite distribuir a carga de atendimento entre assessores. A fila detalha os motivos de cada sinalização, apoiando a preparação do contato e a definição da ação seguinte.

## 8. Cliente 360º

**Nível de análise:** Individual — atendimento e planejamento do relacionamento.

### Objetivo e filtros

Reunir as informações de um cliente em uma única página: cadastro, patrimônio, posições de investimento, captação, relacionamento, oportunidades comerciais e alinhamento à carteira recomendada. O módulo complementa a fila da Central de Ação com o detalhe necessário para preparar o atendimento.

**Recortes:** A página permite consultar clientes por meio do segmentador de código ou da navegação contextual (Drill-through) a partir dos dashboards Carteira e CRM Central de Ação.

No acesso inicial, o cliente 10001 (Felipe Lopes) é apresentado como referência. O botão Limpar Filtros permite iniciar uma nova consulta, enquanto o botão Voltar retorna à análise de origem. A interpretação dos indicadores individuais deve considerar um único cliente no contexto de análise.


![Dashboard Cliente 360º — identificação e patrimônio](../images/07a_cliente_360.png)



### Fontes de dados

| Fonte | Granularidade | Uso na página |
| --- | --- | --- |
| `Dim_Clientes` | Cliente | Identificação, perfil, assessor, datas e status cadastrais |
| `Dim_Produtos` | Produto | Composição da carteira por classe |
| `Fato_Custodia` | Posição de investimento | AUM, rentabilidade acumulada e matriz de posições |
| `vw_nnm` | Registro de cliente e competência | Captação líquida histórica e em 12 meses |
| `vw_patrimonio_historico` | Posição e mês | Evolução estimada do capital aplicado e do valor de mercado |
| `vw_crm_score_global` | Cliente | Quadrante, scores e motivos dos gatilhos |
| `vw_nps_assessor` | Resposta | Histórico de avaliações e comentários |
| `vw_stg_crm_research_rebalanceamento` | Cliente | Alocação real, metas de Research e desvios |
| `Dim_Research`, `Dim_Research_Ativos` | Perfil; ativo de referência por perfil | Carteiras de referência da simulação; a view usa as metas por perfil |
| `Macroclasses Research` | Macroclasse | Tabela auxiliar DAX para o gráfico comparativo |
| `vw_share_of_wallet` | Cliente com Open Finance ativo | Patrimônio conhecido e participação da instituição |
| `Fato_Open_Finance` | Registro de patrimônio externo | Distribuição por instituição e classe de ativo externa |

O segmentador de código e o Drill-through utilizam o campo Dim_Clientes[id_cliente]. A navegação contextual aplica o filtro do cliente escolhido na página de origem, preservando o contexto individual da análise.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `Nome Cliente Selecionado` | Retorna o nome quando existe um único cliente no contexto de filtro; caso contrário, retorna vazio. |
| `AUM Custodiado` | Soma dos valores de mercado das posições |
| `Capital Aplicado Custódia` | Soma do capital originalmente aplicado |
| `Resultado Investimentos Custódia R$` | Soma dos ganhos e perdas das posições |
| `Rentabilidade Custódia %` | Resultado dos investimentos / capital aplicado |
| `NNM Histórico até Set/2026` | NNM de janeiro/2025 a setembro/2026 |
| `NNM Últimos 12 Meses` | NNM de outubro/2025 a setembro/2026 |
| `Matriz Peso na Carteira %` | Patrimônio da linha / patrimônio integral do cliente |
| `Matriz Quantidade Cotas` | Quantidade no nível do produto; vazia nos subtotais |
| `Matriz Preço Médio Compra`, `Matriz Taxa Contratada a.a.`, `Matriz Alíquota IR Estimada %` | Valor único no nível do produto; vazio quando houver valores diferentes |
| `Matriz Data Aplicação`, `Matriz Data Vencimento` | Data única no nível do produto, sem agregar datas de ativos distintos |
| `Research Alocação Real %`, `Research Alocação Recomendada %` | Percentual da macroclasse no cliente e na carteira de referência |
| `Research Desvio por Macroclasse` | Alocação real menos recomendada, em p.p. |
| `Research Desvio de Alocação Total` | Recupera o desvio calculado no SQL quando há patrimônio positivo |
| `Research Limite Desvio %` | 15%, 25% ou 35%, conforme o perfil |
| `Research Status` | Indica necessidade de rebalanceamento, tolerância ou ausência de carteira |
| `Research Cor Desvio` | Código de cor para a formatação condicional |
| `AUM Externo - Cliente`, `AUM Interno Open Finance`, `Share of Wallet %` | Medidas compartilhadas com Comercial |
| `Share of Wallet - Exibição` | Apresenta a participação em formato percentual ou informa ausência de dados |

### Medidas por visual

| Visual | Campos e medidas |
| --- | --- |
| Identificação e cadastro | `Nome Cliente Selecionado`, `Quadrante_CRM` e campos cadastrais da `Dim_Clientes` |
| Cartões patrimoniais | `AUM Custodiado`, `Rentabilidade Custódia %` |
| Cartões CRM | `score_ataque_total`, `score_defesa_total`, `qtd_alertas_criticos` da view global |
| Cartões NNM | `NNM Histórico até Set/2026`, `NNM Últimos 12 Meses` |
| Composição da carteira | `Dim_Produtos[classe_ativo]`, `AUM Custodiado` |
| Evolução patrimonial estimada | `vw_patrimonio_historico[data_historico]`, soma de `valor_aplicado_inicial` e `valor_patrimonio_atualizado` por mês |
| Posições de investimentos | Hierarquia `Fato_Custodia[classe_ativo]` → `[nome_produto]`; medidas Matriz e valores financeiros da custódia |
| Inteligência CRM | `motivos_ataque`, `motivos_defesa`, `alertas_criticos` |
| Histórico NPS | Data, nota, classificação e comentário da resposta |
| Cartões Research | `Research Desvio de Alocação Total`, `Research Limite Desvio %`, `Research Status`, cor condicional |
| Alocação Real × Research | `Macroclasses Research[Macroclasse]`, medidas de alocação real e recomendada |
| Tabela Open Finance | Status cadastral, AUM interno, `AUM Externo - Cliente`, `aum_total_estimado`, `Share of Wallet - Exibição` |
| Instituições e ativos externos | `instituicao_concorrente`, `classe_ativo_externa`, soma de `valor_declarado` em `Fato_Open_Finance` |

### Research: alocação e rebalanceamento

A carteira de referência é definida por perfil de risco. A view SQL agrupa os produtos em seis macroclasses, incluindo o saldo em conta na Renda Fixa/Liquidez, e compara os pesos reais com a `Dim_Research`.

| Macroclasse | Conservador | Moderado | Arrojado |
| --- | ---: | ---: | ---: |
| Renda Fixa | 100% | 65% | 45% |
| FIIs | 0% | 15% | 15% |
| Ações Brasil | 0% | 10% | 20% |
| Internacional | 0% | 5% | 15% |
| Multimercados | 0% | 5% | 0% |
| Alternativos | 0% | 0% | 5% |
| Total | 100% | 100% | 100% |
| Tolerância de desvio | 15% | 25% | 35% |

Na renda fixa, o perfil conservador considera 75% em pós-fixados, 15% em IPCA e 10% em infraestrutura. Os pesos são referências internas da Research simulada.

O desvio total é metade da soma das diferenças absolutas entre os pesos reais e recomendados. Se o desvio superar a tolerância do perfil e houver patrimônio positivo, o status indica rebalanceamento sugerido. O mesmo gatilho alimenta o score de Ataque do CRM (5 pontos para conservadores e 3 para moderados/arrojados). A análise orienta a revisão da carteira, não uma ordem automática de negociação.

![Dashboard Cliente 360º — CRM, Research & Open Finance](../images/07b_cliente_360.png)

### Exemplos DAX

#### Tabela auxiliar e seleção da alocação

```dax
Macroclasses Research =
DATATABLE(
    "Macroclasse", STRING,
    "Ordem", INTEGER,
    {
        {"Renda Fixa", 1},
        {"FIIs", 2},
        {"Ações Brasil", 3},
        {"Internacional", 4},
        {"Multimercados", 5},
        {"Alternativos", 6}
    }
)

Research Alocação Real % =
VAR Classe = SELECTEDVALUE('Macroclasses Research'[Macroclasse])
VAR Patrimonio = SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[patrimonio_total])
RETURN
    IF(
        Patrimonio > 0,
        SWITCH(
            Classe,
            "Renda Fixa", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_rf_total_real]),
            "FIIs", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_fiis_real]),
            "Ações Brasil", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_acoes_br_real]),
            "Internacional", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_internacional_real]),
            "Multimercados", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_multimercados_real]),
            "Alternativos", SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[pct_alternativos_real])
        )
    )
```

A tabela auxiliar fornece as categorias do gráfico. `SELECTEDVALUE` identifica a macroclasse e `SWITCH` seleciona a coluna correspondente da view, sem necessidade de transformar sua estrutura no SQL. A alocação recomendada segue a mesma lógica, utilizando as colunas de metas. A coluna `Ordem` permite ordenar as categorias.

#### Desvio total de alocação

```dax
Research Desvio de Alocação Total =
IF(
    SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[patrimonio_total]) > 0,
    SELECTEDVALUE(vw_stg_crm_research_rebalanceamento[desvio_total_acumulado])
)
```

O SQL calcula o desvio pela soma das diferenças absolutas entre os pesos reais e recomendados, dividida por dois. A divisão evita contar o mesmo remanejamento na origem e no destino quando os pesos são não negativos e somam 100%. O DAX apenas recupera esse resultado, sem recalculá-lo.

#### Alíquota de IR na matriz

```dax
Matriz Alíquota IR Estimada % =
IF(
    ISINSCOPE(Fato_Custodia[nome_produto]),
    SELECTEDVALUE(Fato_Custodia[aliquota_ir_estimada])
)
```

`ISINSCOPE` identifica o nível de produto na matriz. A medida evita somar alíquotas de diferentes posições nas linhas de classe e total. Preço médio, taxa contratada e datas seguem o mesmo princípio. A quantidade é somada apenas no nível de produto.

### Aplicação no atendimento

A página reúne as posições e sua valorização, a captação recente, os motivos de priorização no CRM, o histórico de satisfação, a alocação frente à Research e o patrimônio externo conhecido. O assessor pode usar esse conjunto para preparar uma reunião, avaliar a necessidade de rebalanceamento e identificar oportunidades de ampliar o relacionamento.

O gráfico de evolução patrimonial estima o histórico das posições que compõem a carteira atual com base nas datas de aplicação, valores investidos e referências históricas de preços. Não contempla posições integralmente encerradas nem o histórico completo de movimentações da conta.

## 9. NPS & Experiência do Cliente

**Nível de análise:** Gerencial — qualidade do atendimento.

### Objetivo e filtros

Acompanhar a satisfação dos clientes, a cobertura das pesquisas e as diferenças de atendimento entre segmentos e assessores. A página permite identificar profissionais que precisam de acompanhamento e consultar os comentários das avaliações.

**Recortes:** Mesa/segmento, assessor e período (ano, trimestre e mês); seleção única de zona de satisfação para o ranking de assessores.


![Dashboard NPS](../images/09_nps.png)


### Fontes de dados

| Fonte | Granularidade | Uso na página |
| --- | --- | --- |
| `Fato_NPS` | Uma avaliação | Origem das notas, datas e comentários. |
| `vw_nps_assessor` | Uma avaliação (`id_avaliacao`) | Indicadores, evolução, distribuição e histórico de pesquisas. |
| `Dim_Clientes` | Um cliente | População de referência para cobertura. |
| `Dim_Assessores_Canais` | Um assessor | Filtros e análise por profissional e segmento da mesa. |
| `Dim_Calendario` | Um dia | Análise por ano, trimestre e mês. |
| `NPS_Zonas` | Uma zona | Tabela auxiliar desconectada para filtrar assessores pelo NPS calculado. |

A view relaciona as avaliações da `Fato_NPS` ao cadastro de clientes e assessores com `LEFT JOIN`. A atribuição ao assessor considera o vínculo cadastral da base, não um histórico de mudanças de responsável.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `NPS Total Respostas` | Contagem das avaliações com nota válida de 0 a 10. |
| `NPS Score` | (Promotores − detratores) / respostas válidas × 100. |
| `NPS Clientes Respondentes` | Clientes distintos com pelo menos uma avaliação válida, excluindo IDs vazios. |
| `NPS Cobertura Clientes %` | Clientes respondentes / total de clientes cadastrados no contexto. |
| `NPS Cor Faixa` | Retorna a cor correspondente à zona do NPS; cinza quando não há resultado. |
| `NPS Filtro Zona` | Retorna 1 quando o NPS atende à zona selecionada, ou quando não há zona única selecionada; caso contrário, 0. |

Promotores possuem notas 9–10, neutros 7–8 e detratores 0–6. As duas primeiras medidas são compartilhadas com o Comercial. A cobertura reutiliza `Total Clientes`, da Carteira. O NPS é expresso em pontos, de -100 a 100, e a cobertura em percentual.

### Medidas por visual

| Visual | Agrupamento / campo | Medida ou configuração |
| --- | --- | --- |
| NPS Geral | Contexto do período e da carteira | `NPS Score` |
| Avaliações NPS | Contexto atual | `NPS Total Respostas` |
| Clientes Respondentes | Contexto atual | `NPS Clientes Respondentes` |
| Clientes que Avaliaram (%) | Contexto atual | `NPS Cobertura Clientes %` |
| Distribuição das avaliações | `vw_nps_assessor[classificacao]` | `NPS Total Respostas` |
| NPS por segmento | `vw_nps_assessor[segmento_mesa]` | `NPS Score`, `NPS Cor Faixa` |
| Evolução mensal | `Dim_Calendario[MesAno]` | `NPS Score` |
| NPS por assessor | `Dim_Assessores_Canais[nome]` | `NPS Score`, `NPS Cor Faixa`, filtro `NPS Filtro Zona = 1` |
| Histórico de avaliações | Data, cliente, assessor, nota, classificação e comentário | Campos de `vw_nps_assessor`; nota sem sumarização |

Os gráficos de segmento, evolução e assessor utilizam `NPS Total Respostas` no tooltip. Os segmentadores comerciais e temporais permitem alterar o contexto da análise. O segmentador de zona atua sobre o ranking de assessores por meio da medida de filtro, sem alterar automaticamente os cartões gerais.

### Zonas de satisfação

| Zona | Faixa de NPS |
| --- | --- |
| Excelência | 75 a 100 |
| Qualidade | 50 a menos de 75 |
| Aperfeiçoamento | 0 a menos de 50 |
| Crítica | -100 a menos de 0 |

A tabela `NPS_Zonas` foi criada com `DATATABLE`, com as colunas `Zona`, `Ordem` e `Cor`. Os limites são critérios gerenciais da instituição simulada. A classificação é dinâmica: o mesmo assessor pode mudar de zona conforme o período selecionado.

### Exemplos DAX

#### Cálculo do NPS

```dax
NPS Score =
VAR _TotalRespostas = [NPS Total Respostas]
VAR _Promotores =
    CALCULATE([NPS Total Respostas], KEEPFILTERS(vw_nps_assessor[nota_nps] >= 9))
VAR _Detratores =
    CALCULATE([NPS Total Respostas], KEEPFILTERS(vw_nps_assessor[nota_nps] <= 6))
RETURN
    DIVIDE(_Promotores - _Detratores, _TotalRespostas) * 100
```

A medida-base considera apenas notas válidas entre 0 e 10. `KEEPFILTERS` preserva o contexto da pesquisa e `DIVIDE` retorna vazio quando não há respostas. O NPS consolidado é calculado sobre as respostas, e não pela média simples dos NPS individuais.

#### Clientes respondentes e cobertura

```dax
NPS Clientes Respondentes =
CALCULATE(
    DISTINCTCOUNTNOBLANK(vw_nps_assessor[id_cliente]),
    KEEPFILTERS(
        NOT ISBLANK(vw_nps_assessor[nota_nps]) &&
        vw_nps_assessor[nota_nps] >= 0 &&
        vw_nps_assessor[nota_nps] <= 10
    )
)

NPS Cobertura Clientes % =
DIVIDE([NPS Clientes Respondentes], [Total Clientes])
```

A contagem distingue clientes de avaliações e mantém os mesmos critérios de validade do NPS. A cobertura usa a população cadastrada, não o número de convites de pesquisa enviados.

#### Filtro dinâmico de zonas

```dax
NPS Filtro Zona =
VAR _Score = [NPS Score]
VAR _ZonaSelecionada = SELECTEDVALUE(NPS_Zonas[Zona])
RETURN
    IF(
        ISBLANK(_ZonaSelecionada),
        1,
        IF(
            NOT ISBLANK(_Score) &&
            SWITCH(
                _ZonaSelecionada,
                "Excelência", _Score >= 75,
                "Qualidade", _Score >= 50 && _Score < 75,
                "Aperfeiçoamento", _Score >= 0 && _Score < 50,
                "Crítica", _Score < 0,
                FALSE()
            ),
            1, 0
        )
    )
```

`SELECTEDVALUE` recupera a zona selecionada e `SWITCH` verifica se o NPS do assessor pertence à faixa. O filtro do visual exibe apenas os resultados iguais a 1. O segmentador usa seleção única, pois a expressão não trata múltiplas zonas simultâneas. A medida `NPS Cor Faixa` usa `SWITCH(TRUE(), ...)` para aplicar as cores conforme o score.

### Resultados

| Indicador | 2025 | 2026 | Todos |
| --- | ---: | ---: | ---: |
| Avaliações | 1.282 | 1.200 | 2.482 |
| Clientes respondentes | 1.164 | 1.097 | 2.019 |
| Cobertura cadastral¹ | 23,28% | 21,94% | 40,38% |
| Promotores | 690 | 639 | 1.329 |
| Neutros | 412 | 400 | 812 |
| Detratores | 180 | 161 | 341 |
| NPS | 39,78 | 39,83 | 39,81 |

¹ Cobertura calculada sobre os 5.000 clientes da base cadastral de referência.

| Zona — período completo | Assessores |
| --- | ---: |
| Excelência | 5 |
| Qualidade | 2 |
| Aperfeiçoamento | 12 |
| Crítica | 2 |
| Total | 21 |

O NPS geral ficou praticamente estável entre os anos. No consolidado, 12 dos 21 assessores estão na zona de Aperfeiçoamento e dois na zona Crítica. A diferença entre os extremos (89,74 e -9,24 pontos) indica onde aprofundar a análise de satisfação, considerando também o volume de avaliações e os comentários.

### Destaques por segmento e assessor

| Segmento | NPS | Avaliações |
| --- | ---: | ---: |
| Private | 68,66 | 134 |
| Alta Renda | 45,32 | 534 |
| Multisegmento | 37,34 | 533 |
| Digital/Varejo | 35,52 | 1.281 |

| Assessor / equipe | NPS | Avaliações |
| --- | ---: | ---: |
| Roberto Camargo | 89,74 | 39 |
| Carlos Souza | 87,63 | 97 |
| João Silva | 86,51 | 126 |
| Summit Investimentos | -5,66 | 106 |
| Fernando Dias | -9,24 | 119 |

Private lidera a satisfação, enquanto Digital/Varejo concentra mais da metade das avaliações e apresenta o menor NPS por segmento. Os dois assessores na zona Crítica merecem acompanhamento dos comentários e dos casos de retenção. O volume de respostas deve ser considerado na comparação: Roberto Camargo apresenta o maior NPS, mas com uma amostra menor que outros destaques.

As probabilidades das notas variam por perfil de assessor na geração sintética. A cobertura representa clientes que avaliaram em relação ao cadastro, não a taxa de resposta a convites. O histórico apresenta notas individuais sem sumarização; o NPS geral mantém o contexto de período e carteira, sem ser alterado pela seleção isolada de promotores, neutros ou detratores no gráfico de distribuição.

## 10. Potencial de Receita Fee-Based

**Nível de análise:** Estratégico e gerencial — planejamento de receita.

### Objetivo e filtros

Simular a conversão parcial de clientes do modelo Rebate para Fee-Based e estimar seu impacto na receita anual da carteira elegível.

Na instituição simulada, o Fee-Based é um modelo contratual de serviços de investimento, com remuneração recorrente de 0,65% a.a. sobre o patrimônio custodiado, destinado a clientes com patrimônio a partir de R$ 500 mil.

A página reúne indicadores de adesão, um parâmetro de conversão, a comparação entre receitas atuais e projetadas e a distribuição das oportunidades por assessor.

**Recortes:** Cenários de conversão de 0% a 100% do patrimônio elegível, com detalhamento por segmento e assessor na matriz.


![Dashboard Fee-Based](../images/10_fee_based.png)


### Fontes de dados

| Fonte | Granularidade | Uso |
| --- | --- | --- |
| `Dim_Clientes` | Cliente | Cadastro e adesão |
| `Dim_Assessores_Canais` | Assessor | Segmentação e ranking |
| `Fato_Custodia` | Posição | Patrimônio a valor de mercado |
| `Dim_Produtos` | Produto | Taxa de rebate |
| `vw_stg_crm_relacionamento` | Cliente | Flag de elegibilidade |
| `vw_receitas_fee_base` | Posição | Receita anual estimada |
| `Taxa Conversão Fee Based` | Cenário percentual | Parâmetro numérico desconectado |

A elegibilidade reaproveita `flag_termo_cvm` do CRM: patrimônio custodiado de pelo menos R$ 500 mil e termo não assinado. Na simulação, o termo identifica adesão ao Fee-Based; não é uma equivalência regulatória. A taxa Fee-Based é de 0,65% a.a. sobre toda a custódia, incluindo saldo em conta. O Rebate usa a taxa de cada produto.

### Medidas e regras de negócio

| Medida | Regra |
| --- | --- |
| `AUM Elegível Fee-Based` | Patrimônio dos clientes com flag de elegibilidade |
| `AUM Fee-Based Ativo` | Patrimônio dos clientes já aderentes |
| `Clientes Elegíveis Fee-Based` | Contagem distinta de clientes elegíveis |
| `Clientes Fee-Based Ativos` | Clientes cadastrados com termo assinado |
| `Taxa de Adoção Fee-Based %` | Aderentes / total de clientes cadastrados |
| `Receita Atual Elegíveis Fee-Based` | Receita anual estimada de Rebate dos elegíveis |
| `Valor Taxa Conversão Fee Based` | Percentual inteiro selecionado; padrão 25 |
| `Receita Projetada Fee-Based` | Fee sobre a fração convertida + Rebate remanescente |
| `Receita Incremental Fee-Based` | Receita projetada menos receita atual dos elegíveis |
| `Receita Incremental Fee-Based %` | Incremento / receita atual dos elegíveis |

As medidas reutilizam `AUM Custodiado`, `Total Clientes` e `Receita Anual Estimada` das páginas anteriores. O parâmetro altera a projeção, não o patrimônio ou a adesão observados.

### Exemplos DAX

#### Parâmetro de conversão

```dax
Taxa Conversão Fee Based =
GENERATESERIES(0, 100, 5)

Valor Taxa Conversão Fee Based =
SELECTEDVALUE(
    'Taxa Conversão Fee Based'[Taxa Conversão Fee Based],
    25
)
```

A tabela oferece 21 cenários, de 0 a 100, em intervalos de 5 pontos percentuais. O valor selecionado é convertido em decimal na projeção.

#### Patrimônio elegível

```dax
AUM Elegível Fee-Based =
VAR _ClientesElegiveis =
    CALCULATETABLE(
        VALUES(vw_stg_crm_relacionamento[id_cliente]),
        KEEPFILTERS(vw_stg_crm_relacionamento[flag_termo_cvm] = 1)
    )
RETURN
    CALCULATE(
        [AUM Custodiado],
        KEEPFILTERS(TREATAS(_ClientesElegiveis, Dim_Clientes[id_cliente]))
    )
```

O filtro de elegibilidade é aplicado à dimensão de clientes por `TREATAS`, preservando o recorte de assessor e segmento.

#### Projeção e incremento

```dax
Receita Projetada Fee-Based =
VAR _Conversao = [Valor Taxa Conversão Fee Based] / 100
VAR _TaxaFee = 0.0065
VAR _ReceitaAtual = [Receita Atual Elegíveis Fee-Based]
VAR _ReceitaFee = [AUM Elegível Fee-Based] * _Conversao * _TaxaFee
VAR _ReceitaRebateMantida = _ReceitaAtual * (1 - _Conversao)
RETURN
    _ReceitaFee + _ReceitaRebateMantida

Receita Incremental Fee-Based =
[Receita Projetada Fee-Based] - [Receita Atual Elegíveis Fee-Based]

Receita Incremental Fee-Based % =
DIVIDE([Receita Incremental Fee-Based], [Receita Atual Elegíveis Fee-Based])
```

A fórmula substitui a receita de rebate proporcional ao patrimônio convertido, em vez de somar o Fee-Based à receita existente. O percentual compara receitas do mesmo grupo de clientes.

### Medidas por visual

| Visual | Medida / campo |
| --- | --- |
| Total Clientes | `Total Clientes` |
| Clientes Fee-Based Ativos | `Clientes Fee-Based Ativos` |
| Taxa de adoção | `Taxa de Adoção Fee-Based %` |
| Clientes elegíveis | `Clientes Elegíveis Fee-Based` |
| AUM ativo | `AUM Fee-Based Ativo` |
| AUM elegível | `AUM Elegível Fee-Based` |
| Receita atual / projetada | `Receita Atual Elegíveis Fee-Based` / `Receita Projetada Fee-Based` |
| Incremento Bruto Anual | `Receita Incremental Fee-Based` |
| Rótulo vs. receita atual | `Receita Incremental Fee-Based %` |
| Comparativo de receitas | Medidas de receita atual e projetada |
| Top 10 assessores | `AUM Elegível Fee-Based` por assessor |
| Segmentador | Coluna da tabela `Taxa Conversão Fee Based` |

A matriz agrupa `segmento_mesa` e `nome` de `Dim_Assessores_Canais`, com `Total Clientes`, clientes aderentes, clientes elegíveis, AUM elegível, taxa de adoção e incremento bruto. O ranking usa patrimônio elegível; a matriz permite ordenar também pelo impacto financeiro. O tooltip de metodologia esclarece o universo da projeção e suas limitações.

### Resultados

| Indicador | Valor |
| --- | ---: |
| Clientes cadastrados | 5.000 |
| Fee-Based ativos | 550 |
| Taxa de adoção cadastral | 11,00% |
| AUM Fee-Based ativo | R$ 1.713.135.794,59 |
| Clientes elegíveis | 1.262 |
| AUM elegível | R$ 3.824.997.058,97 |
| Receita anual atual dos elegíveis | R$ 11.669.705,20 |
| Yield dos elegíveis | 0,3051% |

Os elegíveis representam 25,24% dos clientes cadastrados e 62,49% da custódia. No cenário de 50% de conversão, o patrimônio convertido é de R$ 1,91 bilhão e a receita de Fee-Based gerada sobre essa parcela é de R$ 12,43 milhões. Somando R$ 5,83 milhões de Rebate remanescente, a receita projetada dos elegíveis chega a R$ 18,27 milhões.

| Conversão do AUM elegível | Receita projetada (R$ Mi) | Incremento (R$ Mi) | Crescimento dos elegíveis | Impacto na receita estimada total¹ |
| ---: | ---: | ---: | ---: | ---: |
| 0% | 11,67 | 0,00 | 0,00% | 0,00% |
| 25% | 14,97 | 3,30 | 28,26% | 13,41% |
| 50% | 18,27 | 6,60 | 56,53% | 26,81% |
| 75% | 21,56 | 9,89 | 84,79% | 40,22% |
| 100% | 24,86 | 13,19 | 113,05% | 53,62% |

¹ Receita estimada de toda a custódia (Rebate + Fee-Based), sem campanhas comerciais. O cartão mostra o crescimento dos elegíveis, não o impacto total.

| Segmento | AUM elegível (R$ Mi) | Incremento a 50% (R$ Mi) |
| --- | ---: | ---: |
| Private | 1.402,06 | 2,40 |
| Alta Renda | 1.301,48 | 2,25 |
| Multisegmento | 875,99 | 1,53 |
| Digital/Varejo | 245,48 | 0,42 |

Private e Alta Renda concentram 70,46% do incremento estimado. Na simulação de conversão integral por cliente, 1.259 elegíveis apresentam incremento positivo e três apresentam redução de receita. A elegibilidade não exclui clientes com menor retorno para a instituição.

### Limitações

A conversão representa uma fração do patrimônio, não uma quantidade exata de clientes. A receita substituída é proporcional ao AUM convertido, o que pressupõe composição semelhante à do grupo elegível. O patrimônio e as taxas permanecem constantes. Não são considerados custos, impostos, repasses, campanhas, evasão ou adesão efetiva. O resultado é incremento bruto hipotético, não lucro ou previsão. A adequação da cobrança ao cliente deve ser avaliada separadamente.

## 11. Síntese da etapa Power BI

### Principais achados

O patrimônio comercial cresceu 21,43% entre 2025 e 2026, acima do crescimento da receita, de 15,19%. O ROA comercial passou de 0,70% para 0,67%, indicando que o patrimônio médio sob gestão cresceu proporcionalmente mais do que a receita comercial. Paralelamente, a participação do Fee-Based aumentou de 16,81% para 24,63%, refletindo a evolução do modelo de remuneração prevista nas premissas da simulação.

A custódia de setembro apresenta R$ 6,12 bilhões em patrimônio e R$ 24,60 milhões de receita anual estimada. O Fee-Based possui yield de 0,65%, frente a 0,3055% médio no Rebate. A conversão hipotética de 50% do patrimônio elegível acrescentaria R$ 6,60 milhões à receita estimada anual, sem campanhas: +56,53% para os elegíveis e +26,81% sobre a receita de remuneração patrimonial de toda a instituição.

A análise comercial também identifica riscos de relacionamento. Os 1.860 clientes com alertas críticos concentram aproximadamente 51,6% do AUM custodiado. O CRM direciona a atenção a esses relacionamentos e aos 189 clientes em Prioridade Dupla, enquanto o Cliente 360º permite avaliar individualmente a situação. O NPS reforça a necessidade de acompanhamento de equipes com satisfação abaixo do esperado.

### Propostas de ação

- Priorizar o tratamento de alertas críticos e organizar a rotina dos assessores pelos quadrantes e motivos de contato.
- Avaliar a conversão Fee-Based considerando patrimônio elegível, adequação ao perfil, custo e benefício para o cliente, com atenção especial às carteiras Private e Alta Renda.
- Acompanhar o desempenho de captação, atingimento de metas, ROA e NPS por assessor; usar Open Finance para identificar oportunidades de ampliar o relacionamento.
- Em uma operação real, acompanhar os contatos realizados e medir conversão, retenção e evolução de receita após as ações, para calibrar os pesos do CRM.

Os resultados são cenários de uma instituição fictícia. As propostas demonstram como os indicadores podem orientar decisões, sem assumir que a adoção do Fee-Based, por si só, aumentaria satisfação ou retenção.

### Metodologia de análise

| Etapa | Aplicação nesta fase |
| --- | --- |
| Ask | Definir perguntas financeiras, comerciais e de relacionamento |
| Prepare | Identificar fontes, granularidades, datas-base e população de referência |
| Process | Preparar os dados, organizar views, medidas e dimensões |
| Analyze | Reconciliar valores no SQL, decompor indicadores e simular conversão |
| Share | Construir dashboards, tooltips, navegação e documentação |
| Act | Propor priorização de atendimento e avaliação de alternativas de remuneração |

### Validação dos indicadores

Os indicadores foram reconciliados com consultas SQL sobre as fontes do modelo. Entre as conferências: capital aplicado de R$ 4,89 bilhões mais resultado de R$ 1,23 bilhão totalizam a custódia de R$ 6,12 bilhões; o NPS de 39,81 resulta de 1.329 promotores e 341 detratores em 2.482 respostas; os quatro quadrantes do CRM somam 5.000 clientes e as views de score e detalhamento reconciliam as pontuações; o incremento Fee-Based é a diferença entre a receita projetada e a receita atual dos elegíveis.

A documentação técnica de SQL detalha as transformações e regras das views. O foco deste documento é o modelo analítico, os indicadores e sua aplicação no Power BI.
