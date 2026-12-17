# WealthTech | SQL e modelagem analítica

## Objetivo

A camada SQLite organiza os dados gerados em Python para o Power BI. O projeto simula uma corretora de investimentos com 5.000 clientes e 21 assessores e mesas de atendimento, integrando análise financeira, comercial, patrimonial e inteligência de relacionamento. Os dados operacionais são sintéticos; parte das referências históricas de mercado foi obtida por API. Os resultados ilustram o processo analítico, não o desempenho de uma instituição real.

## Tecnologias e arquitetura

- **SQLite:** armazenamento relacional dos dados e das views analíticas.
- **DBeaver:** ambiente de desenvolvimento e exploração das consultas SQL.
- **SQL:** integração, transformação, regras de negócio e validação dos dados.
- **ODBC e Power BI:** conexão à base e modelagem semântica.

### Escolhas tecnológicas

O SQLite foi adotado por sua simplicidade, portabilidade, integração nativa com Python (`sqlite3`) e adequação ao volume de dados do projeto. Sua arquitetura baseada em arquivo facilita a distribuição da base analítica e a reprodução das consultas sem a necessidade de um servidor dedicado.

O DBeaver foi utilizado como ambiente de desenvolvimento SQL, permitindo a exploração das tabelas, inspeção dos dados, criação de views e execução das validações. É um cliente de banco de dados, não o sistema gerenciador.

Essas escolhas atendem ao escopo do portfólio. Em um ambiente corporativo, a infraestrutura poderia ser adaptada a sistemas gerenciadores com recursos adequados às necessidades de processamento, concorrência e governança.

![Fluxo da modelagem analítica SQL](../images/arquitetura_sql.png)

A base contém 14 tabelas físicas e **16 views oficiais**: 12 com consumo analítico direto documentado e quatro dependências intermediárias. A importação de uma tabela no modelo não implica uso direto em um visual. SQL centraliza transformações estruturais e regras de negócio; DAX recalcula indicadores de acordo com filtros e períodos. As agregações redundantes foram retiradas para simplificar a manutenção.

A data-base patrimonial é 30/09/2026. A DRE, a performance comercial, o NNM e o NPS abrangem 2025 e 2026; os indicadores individuais do Cliente 360º limitam NNM a setembro de 2026. O CRM utiliza a posição patrimonial de setembro e sinais de NPS da série simulada. O AUM comercial histórico não constitui uma reconciliação da custódia com o NNM, pois as séries foram geradas separadamente.

## Etapas da modelagem

| Etapa | Finalidade | Arquivo |
| --- | --- | --- |
| 00 — Padronização | Reconstrução de seis tabelas, normalização de datas, declaração de tipos e chaves primárias. | [`00_padronizacao_estrutura_tipagem.sql`](00_padronizacao_estrutura_tipagem.sql) |
| 01 — Sanity check | Profiling, volume, unicidade, completude e integridade referencial. | [`01_sanity_check.sql`](01_sanity_check.sql) |
| Modelagem analítica | Construção das 16 views em ordem de dependência. | [`views/`](views/) |
| 02 — Validação das views | Conciliação dos indicadores, scores e gatilhos de CRM. | [`02_validacao_views.sql`](02_validacao_views.sql) |

A preparação estrutural foi desenvolvida para facilitar o consumo analítico via ODBC e Power BI. A padronização contempla `Dim_Clientes`, `Dim_Produtos`, `Fato_Benchmarks`, `Fato_Custodia`, `Fato_Historico_Precos` e `Fato_NPS`. Os detalhes das conversões e da reconstrução estão na [documentação de padronização](00_documentacao_padronizacao_sql.md).

O script registra a preparação estrutural desenvolvida para integração com o BI. O snapshot oficial preservado contém os dados e as views, mas não apresenta as seis chaves primárias declaradas pelo script. A unicidade das chaves lógicas é conferida por consultas, o que não equivale a uma restrição física. A padronização é disponibilizada para reprodução controlada em uma nova base, sem necessidade de aplicá-la ao snapshot.

## Catálogo das views oficiais

| View | Granularidade | Aplicação |
| --- | --- | --- |
| [`vw_patrimonio_historico`](views/criar_vw_patrimonio_historico.sql) | posição de custódia × fechamento mensal | Cliente 360º; base do patrimônio consolidado |
| [`vw_patrimonio_consolidado_cliente`](views/vw_patrimonio_consolidado_cliente.sql) | cliente × fechamento mensal | Dependência de Share of Wallet e evasão; importada no modelo, sem visual direto comprovado |
| [`vw_resultado_cliente`](views/vw_resultado_cliente.sql) | cliente × classe de ativo | Carteira: resultado, capital aplicado e rentabilidade |
| [`vw_receitas_fee_base`](views/vw_receitas_fee_base.sql) | posição de custódia | Carteira; Fee-Based |
| [`vw_nps_assessor`](views/vw_nps_assessor.sql) | resposta de pesquisa | NPS; Comercial; Cliente 360º; risco de evasão |
| [`vw_nnm`](views/vw_nnm.sql) | registro de performance por cliente/mês | Comercial; Cliente 360º; risco de evasão |
| [`vw_share_of_wallet`](views/vw_share_of_wallet.sql) | cliente com consentimento ativo | Comercial; Cliente 360º; risco de evasão |
| [`vw_dre_gerencial_mensal`](views/vw_dre_gerencial_mensal.sql) | competência mensal | Executivo |
| [`vw_performance_comercial`](views/vw_performance_comercial.sql) | assessor × competência mensal | Comercial |
| [`vw_stg_crm_relacionamento`](views/vw_stg_crm_relacionamento.sql) | cliente | Fee-Based; score global e detalhamento de gatilhos |
| [`vw_stg_crm_compliance`](views/vw_stg_crm_compliance.sql) | cliente | Score global e detalhamento de gatilhos |
| [`vw_stg_crm_research_rebalanceamento`](views/vw_stg_crm_research_rebalanceamento.sql) | cliente | Cliente 360º; score global e detalhamento de gatilhos |
| [`vw_stg_crm_oportunidades_custodia`](views/vw_stg_crm_oportunidades_custodia.sql) | cliente | Score global e detalhamento de gatilhos |
| [`vw_stg_crm_risco_evasao`](views/vw_stg_crm_risco_evasao.sql) | cliente com histórico de posição, última data disponível | Score global e detalhamento de gatilhos |
| [`vw_crm_score_global`](views/vw_crm_score_global.sql) | cliente | CRM Estratégico; Central de Ação; Cliente 360º |
| [`vw_crm_detalhamento_gatilhos`](views/vw_crm_detalhamento_gatilhos.sql) | cliente × categoria × código de gatilho ativo | CRM Estratégico: frequência de motivos e alertas |

## Metodologias SQL

| Técnica | Aplicação |
| --- | --- |
| `JOIN` e `LEFT JOIN` | Integrar clientes, assessores, produtos, posições e movimentações. |
| `GROUP BY` e `SUM(CASE WHEN)` | Consolidar patrimônio e transformar rubricas da DRE em indicadores mensais. |
| CTEs (`WITH`) | Organizar as etapas de cálculo do histórico patrimonial e dos módulos de CRM. |
| Função de janela (`LAG`) | Comparar patrimônio com o mês anterior no módulo de evasão. |
| `CASE WHEN`, `COALESCE`, `NULLIF` e `CAST` | Implementar regras, tratar ausências, evitar divisões por zero e explicitar conversões. |
| `CROSS JOIN`, funções de data e interpolação | Expandir posições abertas por fechamento mensal e estimar a evolução patrimonial. |
| Índices e `AS MATERIALIZED` | Apoiar consultas do histórico e reutilizar resultados intermediários no detalhamento de gatilhos. |

## Principais regras de negócio

### Patrimônio e rentabilidade

O valor de mercado consolidado representa a custódia atual. A rentabilidade é a razão entre o resultado (patrimônio menos capital aplicado) e o capital aplicado, evitando a média simples de retornos individuais. O histórico estimado utiliza cotações de referência ou interpolação linear entre o capital inicial e o valor de mercado das posições abertas. No fechamento de 30/09/2026, utiliza o valor de mercado da custódia, com arredondamento por posição.

### Financeiro e comercial

A DRE mensal usa agregação condicional de rubricas financeiras. O AUM comercial é um estoque de fechamento; receitas, metas e captação líquida são fluxos. A margem é calculada sobre a receita líquida. O ROA comercial é receita anualizada dividida pelo AUM médio mensal. O NPS preserva respostas individuais para permitir filtros dinâmicos; o Share of Wallet divide o patrimônio interno pelo total conhecido dos clientes com consentimento de Open Finance.

### CRM — crescimento e retenção

Cinco módulos identificam condições binárias por cliente: relacionamento (recência de contato, aniversários, proximidade e elegibilidade), compliance (adequação e concentração), Research (desvios em seis macroclasses), oportunidades de custódia (liquidez, vencimentos, saldos, exposição e MTM) e risco de evasão (variação patrimonial, saques, satisfação e participação). O score global aplica pesos e bônus de Ataque e Defesa; os seis alertas críticos formam uma contagem independente. O detalhamento converte condições ativas em registros individuais para análise de frequência.

| Quadrante | Condição no Power BI | Clientes |
| --- | --- | ---: |
| Acompanhamento | Ataque < 40 e Defesa < 20 | 2.508 |
| Crescimento | Ataque ≥ 40 e Defesa < 20 | 1.429 |
| Retenção | Ataque < 40 e Defesa ≥ 20 | 874 |
| Prioridade Dupla | Ataque ≥ 40 e Defesa ≥ 20 | 189 |

A metodologia completa de priorização comercial, incluindo
os critérios de ativação dos gatilhos, pesos individuais,
bônus combinados e alertas críticos, está disponível na
[Documentação da matriz de gatilhos e scores de CRM](01_matriz_gatilhos_crm.md).

**Aplicabilidade em ambientes reais:** embora desenvolvido com dados sintéticos, o modelo foi estruturado a partir de regras de negócio do mercado financeiro. A arquitetura modular permite adaptação a bases reais, atualização periódica dos indicadores e recalibração dos gatilhos, pesos e critérios de priorização conforme a estratégia da instituição. Os scores são explicáveis e não representam probabilidades de conversão ou evasão. A implementação em produção exigiria integração com sistemas corporativos, validação das regras, governança de dados e adequação aos requisitos regulatórios e de privacidade.

### Research e rebalanceamento

Compara alocação real e recomendada por perfil. O desvio total é metade da soma das diferenças absolutas dos pesos; as tolerâncias são 15%, 25% e 35% para Conservador, Moderado e Arrojado, respectivamente. Na classificação do projeto, a macroclasse de renda fixa agrega FI-Infra e liquidez; o alvo conservador dessa macroclasse é 100%. Os limites são internos à simulação.

### Fee-Based

A receita anual estimada usa 0,65% sobre o patrimônio de clientes classificados como Fee-Based e a taxa por produto para Rebate. O cenário de migração considera clientes sem termo assinado e patrimônio de pelo menos R$ 500 mil; a conversão proporcional do AUM elegível é calculada no BI. O termo é um marcador fictício da simulação, não equivalência regulatória.

## Indicadores da base analítica oficial

| Indicador | Resultado |
| --- | ---: |
| Clientes cadastrados / com posições de custódia | 5.000 / 4.751 |
| Posições | 40.303 |
| Capital aplicado | R$ 4,89 bi |
| Patrimônio custodiado, incluindo caixa — set/2026 | R$ 6,12 bi |
| Patrimônio investido, sem caixa — set/2026 | R$ 5,83 bi |
| AUM gerencial de fechamento — dez/2026 | R$ 5,95 bi |
| Resultado acumulado dos investimentos | R$ 1,23 bi |
| Rentabilidade acumulada | 25,13% |
| Receita anual estimada da custódia | R$ 24,60 mi |
| Clientes com Open Finance / posições externas | 1.967 / 4.905 |
| Respostas NPS válidas / respondentes únicos | 2.482 / 2.019 |
| NPS geral | 39,81 |
| Scores médios de Ataque / Defesa | 30,87 / 11,43 |
| Clientes com alertas críticos / ocorrências | 1.860 / 2.185 |
| Clientes elegíveis a Fee-Based | 1.262 |

O patrimônio custodiado é a posição consolidada de investimentos e caixa. O AUM gerencial é a série mensal simulada usada na DRE e na performance comercial; foi construída separadamente do NNM e não precisa coincidir com a custódia patrimonial.

## Qualidade e validação dos dados

A validação foi organizada em dois scripts de leitura:

| Script | Etapa | Escopo |
| --- | --- | --- |
| [`01_sanity_check.sql`](01_sanity_check.sql) | Após a carga e preparação estrutural | Volumetria, integridade referencial, unicidade, nulos, validade de notas NPS, totais financeiros, ticket médio e pesos da Research. |
| [`02_validacao_views.sql`](02_validacao_views.sql) | Após a criação das views | Catálogo oficial, reconciliação patrimonial e financeira, indicadores de referência, unicidade do CRM, quadrantes, scores e alertas críticos. |

### Resultados de referência das validações

| Verificação | Resultado |
| --- | ---: |
| Tabelas físicas / views oficiais | 14 / 16 |
| Posições com cliente ou produto órfão | 0 |
| Duplicidades nas chaves testadas (clientes, produtos, custódia, preços e NNM) | 0 |
| Nulos nos campos críticos testados da custódia | 0 |
| Notas NPS inválidas / diferença na contagem de respostas | 0 / 0 |
| Soma dos pesos da Research (carteiras e ativos de referência) | 100% por perfil |
| Diferença do AUM histórico no fechamento (histórico menos custódia) | −R$ 0,31 |
| Diferenças de capital, AUM e resultado na view por cliente | R$ 0,00 |
| Linhas / clientes distintos no score global | 5.000 / 5.000 |
| Divergências entre scores de Ataque, Defesa e gatilhos críticos | 0 / 0 / 0 |
| Duplicidades na chave lógica dos gatilhos | 0 |

As validações registradas durante o desenvolvimento foram realizadas em uma cópia do SQLite, com as 16 definições das views e os pesos finais da Research. A diferença de R$ 0,31 no histórico decorre do arredondamento por posição; adotou-se tolerância de R$ 1,00 para essa reconciliação nesta base simulada. Os testes são pontuais e não constituem auditoria integral do banco. Os valores de referência correspondem à base analítica oficial utilizada no Power BI.

## Premissas e limitações

O histórico patrimonial não contempla posições encerradas; as projeções de receita não equivalem a receitas realizadas. O CRM usa regras heurísticas, não um modelo preditivo de churn, e os scores podem superar 100, sem representar probabilidades. A etapa de evasão usa a maior nota NPS disponível, não necessariamente a última; não há histórico completo de contatos. A métrica de Share of Wallet depende dos dados disponíveis por Open Finance. Critérios de risco, cobertura FGC, suitability e elegibilidade são simplificações do cenário fictício. No SQLite, `DATE` é uma declaração de tipo, não um tipo de armazenamento nativo.

## Como consultar ou reproduzir

### Consulta ao projeto concluído

Abra o arquivo `wealthtech_db.sqlite` da raiz do projeto no DBeaver ou em outro cliente SQLite. O snapshot já contém as 14 tabelas e as 16 views oficiais utilizadas na construção do Power BI. Não é necessário executar o pipeline ou recriar as views para consultar os resultados. Os scripts de validação podem ser executados em modo somente leitura.

A execução de referência do notebook Python possui 4.938 posições de Open Finance; o snapshot analítico utilizado no BI possui 4.905. A causa específica dessa diferença não foi identificada. Os indicadores deste README correspondem à base analítica e aos resultados documentados dessa versão. Contagens coincidentes não garantem igualdade de conteúdo.

### Reprodução em uma nova base (opcional)

1. Execute o notebook Python em um diretório isolado para gerar um novo SQLite e confira as auditorias.
2. Faça uma cópia de segurança da nova base e execute a padronização estrutural, observando as orientações da documentação específica. O script utiliza `DROP TABLE` e não deve ser aplicado indiscriminadamente.
3. Execute `01_sanity_check.sql` e investigue eventuais inconsistências.
4. Crie as views na seguinte ordem de dependência (SQLite 3.35 ou superior, devido a `AS MATERIALIZED`):
   - `criar_vw_patrimonio_historico.sql` (inclui criação de índices) e `vw_patrimonio_consolidado_cliente.sql`;
   - `vw_resultado_cliente`, `vw_receitas_fee_base`, `vw_nps_assessor`, `vw_nnm`, `vw_dre_gerencial_mensal` e `vw_performance_comercial`;
   - `vw_share_of_wallet`;
   - `vw_stg_crm_relacionamento`, `vw_stg_crm_compliance`, `vw_stg_crm_research_rebalanceamento`, `vw_stg_crm_oportunidades_custodia` e `vw_stg_crm_risco_evasao`;
   - `vw_crm_score_global` e `vw_crm_detalhamento_gatilhos`.
5. Execute `02_validacao_views.sql`, confira os resultados e, somente se desejar usar a nova base, configure a conexão ODBC e atualize uma cópia do Power BI. Algumas consultas são computacionalmente mais pesadas.

A reprodução é opcional e pode gerar indicadores diferentes. Preserve o snapshot e o PBIX oficiais. Para medidas DAX, visuais e interpretação dos resultados, consulte o [README Power BI](../powerbi/README_PowerBI.md) e a [documentação técnica do Power BI](../powerbi/01_documentacao_powerbi.md).

## Uso de inteligência artificial

Desenvolvimento assistido por IA, incluindo apoio à construção e revisão de consultas, estudo das metodologias, depuração e documentação. A experiência no mercado financeiro orientou a definição das regras de negócio, a interpretação dos indicadores e a validação iterativa dos resultados.
