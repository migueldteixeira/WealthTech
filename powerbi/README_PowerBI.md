# WealthTech | Power BI — inteligência de negócio

## Objetivo

Transformar dados patrimoniais, financeiros, comerciais e de relacionamento em informações para a gestão de uma instituição fictícia de Wealth Management, da visão executiva ao atendimento individual.

O relatório permite acompanhar a eficiência da operação, identificar oportunidades de crescimento, priorizar ações de retenção e simular alternativas de remuneração sobre o patrimônio custodiado.

**[Acessar Dashboard Interativo no Power BI (Online)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)**

[![Página inicial do WealthTech — clique para abrir o dashboard interativo](../images/00_inicio.png)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)

## Modelo analítico

Os dados sintéticos gerados em Python são armazenados em SQLite e preparados na camada SQL. O Power BI consome o snapshot analítico oficial do projeto por ODBC.

- **Power Query:** preparação dos campos para integração ao modelo, incluindo datas e competências mensais.
- **Modelo semântico:** dimensões compartilhadas de clientes, produtos, assessores, calendário e Research, relacionadas às tabelas fato e views analíticas.
- **DAX:** medidas dinâmicas, indicadores temporais, margens, participação patrimonial e cenários de conversão Fee-Based.
- **Interatividade:** filtros, indicadores (bookmarks), navegação entre páginas, tooltips e drill-through para a visão individual do cliente.

A camada SQL concentra as regras de negócio e o cálculo dos scores de CRM. O DAX complementa a agregação, a classificação dos quadrantes e a análise conforme os filtros selecionados. O modelo diferencia indicadores de fluxo, acumulados no período, de indicadores de saldo, apresentados na última competência disponível.

## Dashboards

Além da página inicial, o relatório contém oito páginas analíticas.

| Página | Finalidade de negócio |
| --- | --- |
| [Executivo & Financeiro](01_documentacao_powerbi.md#3-executivo--financeiro) | Acompanhar DRE, receitas, despesas, margens, EBITDA, lucro e evolução do AUM. |
| [Comercial & Performance de Assessor](01_documentacao_powerbi.md#4-comercial--performance-de-assessor) | Avaliar NNM, metas de campanha, ROA comercial, receita e desempenho por assessor e canal. |
| [Carteira, Risco & Rentabilidade](01_documentacao_powerbi.md#5-carteira-risco--rentabilidade) | Analisar custódia, alocação, concentração, rentabilidade e remuneração patrimonial. |
| [CRM Estratégico](01_documentacao_powerbi.md#6-crm-estratégico) | Segmentar clientes por oportunidades comerciais, riscos de relacionamento e alertas críticos. |
| [CRM Central de Ação](01_documentacao_powerbi.md#7-crm-central-de-ação) | Organizar a fila de atendimento e acompanhar prioridades por assessor. |
| [Cliente 360º](01_documentacao_powerbi.md#8-cliente-360º) | Integrar patrimônio, movimentações, NPS, CRM, Research e Open Finance no atendimento individual. |
| [NPS & Experiência do Cliente](01_documentacao_powerbi.md#9-nps--experiência-do-cliente) | Monitorar satisfação, cobertura das pesquisas e oportunidades de melhoria por equipe. |
| [Potencial de Receita Fee-Based](01_documentacao_powerbi.md#10-potencial-de-receita-fee-based) | Simular conversão de patrimônio elegível do Rebate para Fee-Based e estimar o impacto na receita. |

## Principais resultados e aplicações

### Desempenho financeiro e comercial

![Dashboard Executivo e Financeiro](../images/02_executivo.png)

| Indicador | Resultado de referência |
| --- | ---: |
| Clientes cadastrados / assessores e canais | 5.000 / 21 |
| Patrimônio custodiado — set/2026 | R$ 6,12 bilhões |
| AUM gerencial de fechamento — dez/2026 | R$ 5,95 bilhões (sem saldo c/c) |
| Rentabilidade acumulada da custódia | 25,13% |
| Receita bruta — 2026 | R$ 36,45 milhões |
| EBITDA — 2026 | R$ 13,98 milhões |
| Lucro líquido — 2026 | R$ 9,43 milhões |
| Captação líquida (NNM) — 2025–2026 | R$ 1,50 bilhão |
| NPS — 2025–2026 | 39,81 pontos |
| Adesão ao Open Finance — set/2026 | 39,34% |

Entre 2025 e 2026, o AUM comercial cresceu 21,43% e a receita bruta aumentou 15,19%, enquanto o ROA comercial anualizado passou de 0,70% para 0,67%. A análise identifica uma oportunidade de melhorar a eficiência da monetização do patrimônio, mesmo em um cenário de crescimento.

O patrimônio custodiado representa a posição consolidada dos investimentos e do caixa na data-base patrimonial. O AUM gerencial corresponde à série mensal simulada utilizada na DRE e na análise comercial, construída por metodologias independentes da custódia, para fins de análise em power BI.

### CRM — inteligência comercial e retenção

![Dashboard CRM Estratégico](../images/05_crm_estrategico.png)

O modelo utiliza gatilhos ponderados de **Ataque** (crescimento) e **Defesa** (retenção), com bônus por combinações de condições e uma camada independente de alertas críticos. A matriz utiliza os limites de 40 pontos de Ataque e 20 de Defesa para classificar os clientes.

![Matriz de priorização do CRM](../images/05a_matriz_priorizacao.png)

| Quadrante | Clientes | Estratégia |
| --- | ---: | --- |
| Acompanhamento | 2.508 | Manter a rotina de relacionamento. |
| Crescimento | 1.429 | Priorizar captação e expansão comercial. |
| Retenção | 874 | Atuar preventivamente sobre sinais de risco. |
| Prioridade Dupla | 189 | Conciliar retenção e oportunidades comerciais. |

Os **1.860 clientes com alertas críticos** representam 37,20% da base e concentram aproximadamente 51,6% do patrimônio custodiado. A Central de Ação transforma os indicadores em uma fila de atendimento por assessor, quadrante, motivos e alertas. Os scores são heurísticos de priorização, não probabilidades de evasão ou de conversão.

**Aplicabilidade em ambientes reais:** embora desenvolvido
com dados sintéticos, o modelo pode ser adaptado a bases
corporativas reais, permitindo a atualização periódica
dos indicadores e a recalibração dos gatilhos e scores
conforme a estratégia comercial da instituição, mediante
validação e adequação aos requisitos de governança.

### Cliente 360º — atendimento individual

![Dashboard Cliente 360º](../images/07a_cliente_360.png)

A navegação contextual a partir da Carteira e da Central de Ação permite investigar cada relacionamento, reunindo posições, rentabilidade, captação, satisfação, patrimônio externo e recomendações de Research. A comparação de alocação considera o perfil de risco e suas tolerâncias de desvio, apoiando a preparação do contato e a avaliação de rebalanceamento.

### Fee-Based — simulação de receita

![Dashboard Potencial de Receita Fee-Based](../images/10_fee_based.png)

A simulação identifica 1.262 clientes elegíveis, com R$ 3,82 bilhões em patrimônio, e utiliza um parâmetro dinâmico de conversão entre 0% e 100% do AUM elegível. A taxa de remuneração Fee-Based adotada é de 0,65% a.a.

| Cenário de conversão de 50% do AUM elegível | Resultado |
| --- | ---: |
| Receita anual atual dos elegíveis | R$ 11,67 milhões |
| Receita anual projetada dos elegíveis | R$ 18,27 milhões |
| Incremento anual estimado | R$ 6,60 milhões |
| Crescimento da receita dos elegíveis | 56,53% |
| Impacto na receita patrimonial estimada total | 26,81% |

O cenário ajuda a dimensionar oportunidades por segmento e assessor. Não representa faturamento realizado, lucro ou previsão de adesão: pressupõe patrimônio e taxas constantes, sem incorporar custos, impostos, campanhas ou repasses.

## Qualidade dos dados e limitações

Os indicadores foram conciliados com as fontes SQL na etapa de desenvolvimento. A posição patrimonial de referência é 30/09/2026; as séries de DRE, performance comercial, NNM e NPS abrangem 2025–2026, com recortes específicos por página descritos na documentação técnica.

Os valores são simulados. O AUM comercial histórico, a custódia e o NNM possuem metodologias distintas e não constituem uma reconciliação histórica de fluxos e retornos. O relatório preserva a base analítica oficial, que não corresponde necessariamente a uma nova execução do pipeline Python.

## Arquivos e documentação

- [Relatório Power BI (público)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)
- [Documentação técnica completa](01_documentacao_powerbi.md) — imagens de todas as páginas, modelo semântico, fontes, medidas DAX, regras de negócio, análises e limitações.
- [Camada SQL](../sql/README_SQL.md) — arquitetura das views e metodologia analítica.
- [Matriz de gatilhos e scores do CRM](../sql/01_matriz_gatilhos_crm.md) — critérios, pesos, bônus e alertas críticos.
- [Pipeline Python](../python/README_Python.md) — geração, integração e auditoria dos dados.

Para explorar todas as páginas de forma interativa, acesse o **[Relatório Power BI (público)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9)** — não exige login nem instalação. As imagens e a documentação técnica também permitem conhecer a estrutura, as medidas DAX e os resultados sem sair do GitHub.

Por boas práticas e para não redistribuir bases históricas de cotações, o arquivo `.pbix` e o banco SQLite são mantidos apenas localmente para atualização e preservação do snapshot oficial.

Projeto desenvolvido com auxílio de IA, combinando experiência no mercado financeiro, definição de regras de negócio, estudo das metodologias e validação dos resultados.
