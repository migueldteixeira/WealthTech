# WealthTech | Python — geração e preparação dos dados

## Objetivo

Construir uma base de dados sintéticos que represente a operação de uma instituição de Wealth Management, integrando informações cadastrais, patrimoniais, comerciais e financeiras com séries históricas de mercado.

O pipeline permite estudar alocação de investimentos, rentabilidade, satisfação dos clientes, captação líquida, oportunidades comerciais e resultados gerenciais. Os dados são persistidos em SQLite para a modelagem analítica em SQL e a visualização no Power BI.

## Fluxo do pipeline

![Fluxo do pipeline Python](../images/arquitetura_python.png)

## Tecnologias e fontes de dados

- **Python e Jupyter Notebook / Google Colab:** geração, extração, tratamento e validação dos dados.
- **Pandas e NumPy:** manipulação de dados, simulações estatísticas e cálculos financeiros.
- **SQLite:** armazenamento relacional e consultas de auditoria.
- **Yahoo Finance (yfinance):** cotações de ativos negociados em bolsa, Ibovespa e IVVB11.
- **CVM:** cotas históricas de fundos de investimento, identificados por CNPJ.
- **Banco Central (SGS):** séries de CDI e IPCA.

## Etapas do pipeline

| Etapa | Metodologias e regras de negócio | Tabelas geradas |
|---|---|---|
| 01 — Cadastro e estrutura comercial | Distribuições normal e uniforme, sorteios categóricos e probabilidades condicionadas para simular segmentos, perfis de risco e relacionamento com assessores. | `Dim_Clientes`, `Dim_Assessores_Canais` |
| 02 — Produtos e Research | Catálogo parametrizado, deduplicação, identificação de fundos por CNPJ, taxas de rebate e carteiras recomendadas por perfil de investidor. | `Dim_Produtos`, `Dim_Fundos_CVM`, `Dim_Research`, `Dim_Research_Ativos` |
| 03 — Preços e benchmarks | Extração de séries externas, processamento ZIP/CSV, requisições concorrentes com três workers na CVM, consolidação mensal e capitalização de índices em base 100. | `Fato_Historico_Precos`, `Fato_Benchmarks` |
| 04 — Custódia | Alocação condicionada ao patrimônio e perfil de risco; Dirichlet para pesos de carteira, Beta para datas de aplicação de ativos cotados, capitalização e marcação a mercado aproximada para renda fixa direta. | `Fato_Custodia` |
| 05 — NPS | Amostragem probabilística e distribuição de notas condicionada ao perfil de atendimento dos assessores, com variação aleatória. | `Fato_NPS` |
| 06 — NNM e Open Finance | Probabilidades de aporte e resgate, sazonalidade comercial e distribuição Dirichlet do patrimônio externo entre classes de ativos de clientes com consentimento. | `Fato_Performance_Comercial`, `Fato_Open_Finance` |
| 07 — DRE e performance comercial | Média ponderada de rebate, juros compostos inversos, interpolação da participação Fee-Based, rateio proporcional de receitas e AUM, metas por segmento e premissas de despesas e repasses. | `Fato_DRE`, `Fato_Comercial_Mensal` |

## Granularidade e recorte temporal

- **Custódia:** uma linha por posição de investimento, não por operação; data-base de 20/09/2026 e cotações com corte mensal em 30/09/2026. A referência cadastral é 01/09/2026.
- **Mercado:** preços por produto e mês, com cobertura variável; cotas CVM de jan/2022 a set/2026 e benchmarks de jan/2016 a set/2026. IVVB11 é utilizado como proxy de exposição ao S&P 500 em reais.
- **Comercial:** NPS por resposta; NNM por cliente elegível e mês; Open Finance por cliente, instituição e classe de ativo; DRE por mês e rubrica; performance comercial por assessor/canal e mês. NNM, DRE e performance comercial abrangem jan/2025 a dez/2026; NPS cobre aproximadamente 24 meses.

## Resultados da execução de referência do notebook

| Indicador | Resultado |
|---|---:|
| Tabelas físicas | 14 |
| Clientes e assessores/canais | 5.000 e 21 |
| Produtos e fundos identificados por CNPJ | 130 e 31 |
| Preços históricos (Yahoo Finance + CVM) | 9.722 (7.955 + 1.767) |
| Registros de benchmarks | 516 |
| Posições de custódia | 40.303 |
| Patrimônio custodiado | R$ 6,12 bilhões |
| Avaliações NPS | 2.482 |
| Registros mensais de NNM | 114.024 |
| Posições de Open Finance | 4.938 |
| Registros DRE e performance comercial | 456 e 504 |

## Qualidade e validação dos dados

As quatro auditorias ao final do notebook utilizam SQL e Pandas em modo somente leitura, sem dependência das views analíticas.

| Auditoria | Verificações e resultados da execução de referência |
|---|---|
| 08 — Integridade e cobertura | Contagens das 14 tabelas coincidentes com a referência; zero preços inválidos e chaves de cotação repetidas ou nulas; 100% de alocação detalhada de Research por perfil. |
| 09 — Custódia | Distribuição patrimonial, rentabilidade, taxas e marcação a mercado; 22.160 posições cotadas auditadas, sem preços ausentes ou divergências acima das tolerâncias. |
| 10 — Simulações comerciais | Tendências mensais de NNM, NPS e NNM por perfil de assessor; nenhuma posição externa sem consentimento ativo registrado na base. |
| 11 — Conciliação financeira | 24 meses, 21 registros comerciais por mês e diferença máxima de R$ 0,03 tanto em receita bruta quanto em AUM entre Comercial e DRE (tolerância de R$ 0,12 para arredondamentos). |

As verificações são comparativas e exploratórias: não constituem testes exaustivos nem bloqueiam automaticamente a execução.

## Como consultar ou reproduzir

Abra o notebook público [Projeto_Wealthtech_Pipeline.ipynb](Projeto_Wealthtech_Pipeline.ipynb) em Jupyter ou Google Colab. São necessárias as bibliotecas pandas, NumPy, yfinance, requests, urllib3, python-dateutil e IPython, além da biblioteca padrão do Python. A primeira célula instala yfinance; as versões das dependências não estão fixadas.

Execute sequencialmente em um diretório isolado **apenas se desejar gerar uma nova base**. O notebook grava `wealthtech_db.sqlite`, `fato_dre_24_meses.csv` e `fato_comercial_mensal.csv`. As tabelas são recriadas com `if_exists="replace"`; não execute sobre o banco analítico oficial, pois isso pode substituir dados e remover restrições ou índices. Confira a cobertura das fontes e os resultados das auditorias antes de avançar.

**Base analítica oficial:** o SQLite mantido localmente no projeto (não redistribuído neste repositório) é o snapshot utilizado na construção do Power BI. Ele preserva os dados e as views dessa versão. A execução de referência do notebook contém 4.938 posições de Open Finance, enquanto o snapshot possui 4.905. Não foi determinada a causa específica da diferença, e não se presume igualdade dos demais valores apenas pela coincidência das contagens. Para consultar os dashboards, acesse o [Relatório Power BI (público)](https://app.powerbi.com/view?r=eyJrIjoiMzViMTY3N2EtMmM5MC00ZGUyLWE1NWYtZDI5Zjk2Nzc2NDg1IiwidCI6IjNiNGM5MjkyLTUzOTUtNGM3Yi04ZGZhLWM2NTcxY2NiM2QwNyJ9); uma nova geração exige validação própria antes de substituir a base analítica.

A padronização de estrutura e tipagem e a criação das views são documentadas separadamente na etapa SQL.

## Premissas e limitações

- Clientes, carteiras, NPS, NNM, Open Finance, receitas e custos são simulados. As regras de Suitability, FGC, tributação e remuneração são aproximações didáticas; o termo CVM 179 é utilizado como marcador convencional de Fee-Based, não como equivalência jurídica.
- A disponibilidade de Yahoo Finance, CVM e BCB pode afetar a cobertura histórica. O código possui alternativas de contingência, usa preços Yahoo sem ajuste automático e mantém `verify=False` nas requisições ao BCB (verificação TLS desativada, inadequada para produção). Sementes fixas não garantem reprodução exata diante de alterações nas fontes, bibliotecas ou ordem de execução.
- A renda fixa direta utiliza precificação aproximada; quantidade de cotas e preço médio não são recalculados nesse ramo e não devem ser utilizados para esses títulos. A auditoria de cotações exclui a renda fixa direta e o caixa.
- O NNM utiliza patrimônio-base fixo, e o crescimento do AUM gerencial é simulado independentemente do NNM. Portanto, a evolução gerencial não representa uma reconstrução real dos fluxos de custódia.

## Uso de inteligência artificial

Desenvolvimento assistido por IA, incluindo apoio substancial à escrita dos códigos, estudo das metodologias, investigação de inconsistências e documentação. A experiência no mercado financeiro orientou as regras de negócio e a validação iterativa dos resultados.
